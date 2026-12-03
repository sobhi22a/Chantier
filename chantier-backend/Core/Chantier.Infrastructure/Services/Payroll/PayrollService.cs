using Chantier.Core.Abstractions;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Payroll;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Entities.Works;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Payroll;
using Chantier.Core.Sites;
using Chantier.Core.Validation;
using Chantier.Core.Works;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Chantier.Infrastructure.Services.Works;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Payroll;

/// <summary>
/// Paie des personnes, tous chantiers confondus. Toutes les ecritures passent sous le verrou <see cref="Lock"/>, partage avec la
/// modification des taches : une tache ne peut ni etre payee deux fois ni changer pendant qu'elle est mise sur une fiche.
/// Salaires et prix : jamais dans les logs (regle 8).
/// </summary>
public sealed class PayrollService(
    ApplicationDbContext db,
    IUserDirectory directory,
    ICurrentUser currentUser,
    IUserPermissions permissions,
    TimeProvider time) : IPayrollService
{
    /// <summary>Ressource du verrou applicatif de la paie.</summary>
    public const string Lock = "payroll";

    private const int HistorySize = 60;

    /// <summary>Taches deja payees encore montrees avec leur historique.</summary>
    private const int PaidTasksShown = 50;

    private Guid Actor => currentUser.Id ?? throw new NotFoundException();

    public async Task<PayrollExport> ExportAsync(
        string? month, PayrollPersonKind? kind = null, CancellationToken cancellationToken = default)
        => PayrollWorkbook.Build(await MonthAsync(month, kind, cancellationToken));

    public async Task<PayrollMonthResponse> MonthAsync(
        string? month, PayrollPersonKind? kind = null, CancellationToken cancellationToken = default)
    {
        var period = MonthText.Parse(month);
        var slips = await db.Payslips.AsNoTracking().Include(slip => slip.Lines)
            .Where(slip => slip.Month == period.From)
            .ToListAsync(cancellationToken);
        var settings = (await db.TierPays.AsNoTracking().Include(pay => pay.Rates).ToListAsync(cancellationToken))
            .ToDictionary(pay => pay.TierId);
        var pending = await PendingAsync(settings.Values, period.To, null, cancellationToken);
        var defaults = await DefaultRatesAsync(cancellationToken);
        var responses = (await ToResponsesAsync(slips, cancellationToken)).ToDictionary(slip => slip.TierId);

        // Avances des caisses (US-CAI-005) : meme regle que la liste des avances, sans les rejetees ni les annulees.
        var advances = await db.CashExpenses.AsNoTracking()
            .Where(expense => expense.TierId != null && expense.Date >= period.From && expense.Date <= period.To
                && expense.Status != CashExpenseStatus.Cancelled && expense.Status != CashExpenseStatus.Rejected)
            .GroupBy(expense => expense.TierId!.Value)
            .Select(group => new { TierId = group.Key, Amount = group.Sum(expense => expense.Amount) })
            .ToDictionaryAsync(item => item.TierId, item => item.Amount, cancellationToken);

        // Les personnes actives, et celles qui ne le sont plus mais ont une fiche ce mois-ci ou du travail a payer.
        var relevant = responses.Keys.Concat(pending.Keys).ToHashSet();
        var people = (await PeopleAsync(cancellationToken))
            .Where(person => person.IsActive || relevant.Contains(person.Id) || advances.ContainsKey(person.Id))
            .Where(person => kind is null || person.Kind == kind)
            .OrderBy(person => NameNormalizer.Normalize(person.FullName), StringComparer.Ordinal)
            .ThenBy(person => person.Id)
            .ToList();

        var rows = people.Select(person =>
        {
            var pay = settings.GetValueOrDefault(person.Id);
            var tasks = pending.GetValueOrDefault(person.Id) ?? [];
            var priced = tasks.Select(task => (Task: task, Price: PriceFor(pay, task, defaults))).ToList();
            return new PayrollRow(
                person.Id,
                person.Kind,
                person.FullName,
                person.IsActive,
                pay?.Mode,
                pay?.MonthlySalary,
                priced.Count,
                priced.Where(item => item.Price is not null).Sum(item => PayrollRules.TaskAmount(
                    item.Task.Quantity, item.Price!.Value, item.Task.PercentBefore, 100 - item.Task.PercentBefore)),
                priced.Count(item => item.Price is null),
                advances.GetValueOrDefault(person.Id),
                responses.GetValueOrDefault(person.Id));
        }).ToList();

        var listed = rows.Select(row => row.Payslip).OfType<PayslipResponse>().ToList();
        var total = listed.Sum(slip => slip.NetAmount);
        var paid = listed.Where(slip => slip.IsPaid).Sum(slip => slip.NetAmount);
        return new PayrollMonthResponse(MonthText.Of(period.From), total, paid, total - paid, slips.Count(slip => !slip.IsPaid), rows);
    }

    public async Task<TierPayResponse> GetSettingsAsync(Guid tierId, CancellationToken cancellationToken = default)
    {
        var tier = await LoadTierAsync(tierId, cancellationToken);
        var pay = await db.TierPays.AsNoTracking().Include(candidate => candidate.Rates)
            .FirstOrDefaultAsync(candidate => candidate.TierId == tierId, cancellationToken);
        return await ToSettingsAsync(tier, pay, cancellationToken);
    }

    public async Task<PayrollTasksResponse> TasksAsync(Guid tierId, string? month, CancellationToken cancellationToken = default)
    {
        var period = MonthText.Parse(month);
        await LoadTierAsync(tierId, cancellationToken);
        var pay = await db.TierPays.AsNoTracking().Include(candidate => candidate.Rates)
            .FirstOrDefaultAsync(candidate => candidate.TierId == tierId, cancellationToken);
        var slip = await db.Payslips.AsNoTracking()
            .FirstOrDefaultAsync(candidate => candidate.TierId == tierId && candidate.Month == period.From, cancellationToken);

        var source = db.WorkTasks.AsNoTracking()
            .Where(task => task.TierId == tierId && task.Status != WorkTaskStatus.Cancelled);
        var open = await source.Where(task => task.PaidPercent < 100).ToListAsync(cancellationToken);
        var settled = await source.Where(task => task.PaidPercent >= 100)
            .OrderByDescending(task => task.CompletedOn)
            .ThenByDescending(task => task.CreatedAt)
            .Take(PaidTasksShown)
            .ToListAsync(cancellationToken);
        var tasks = open.Concat(settled).ToList();
        var defaults = await DefaultRatesAsync(cancellationToken);

        var taskIds = tasks.Select(task => task.Id).ToList();
        var history = await (
                from line in db.PayslipLines.AsNoTracking()
                join payslip in db.Payslips.AsNoTracking() on line.PayslipId equals payslip.Id
                where taskIds.Contains(line.TaskId)
                select new { Line = line, Slip = payslip })
            .ToListAsync(cancellationToken);
        var byTask = history.ToLookup(item => item.Line.TaskId);

        var siteIds = tasks.Select(task => task.SiteId).Distinct().ToList();
        var sites = await db.Sites.AsNoTracking()
            .Where(site => siteIds.Contains(site.Id))
            .ToDictionaryAsync(site => site.Id, site => site.Name, cancellationToken);
        var zoneIds = tasks.Select(task => task.ZoneId).Distinct().ToList();
        var zones = await db.Zones.AsNoTracking()
            .Where(zone => zoneIds.Contains(zone.Id))
            .ToDictionaryAsync(zone => zone.Id, cancellationToken);
        var tradeIds = tasks.Select(task => task.TradeId).Distinct().ToList();
        var trades = await db.Trades.AsNoTracking()
            .Where(trade => tradeIds.Contains(trade.Id))
            .ToDictionaryAsync(trade => trade.Id, cancellationToken);
        var users = await directory.GetNamesAsync(history.Select(item => item.Slip.PaidBy).OfType<Guid>(), cancellationToken);

        var items = tasks
            .Select(task =>
            {
                var lines = byTask[task.Id].OrderBy(item => item.Slip.Month).ToList();
                var own = lines.FirstOrDefault(item => item.Slip.Id == slip?.Id)?.Line;
                var zone = zones[task.ZoneId];
                var price = own?.UnitPrice ?? lines.LastOrDefault()?.Line.UnitPrice ?? RateOf(pay, task.TradeId, task.Unit, defaults);
                return new PayrollTaskResponse(
                    task.Id,
                    task.Number,
                    task.SiteId,
                    sites.GetValueOrDefault(task.SiteId, string.Empty),
                    WorkTaskService.ToZone(zone),
                    task.TradeId,
                    trades[task.TradeId].NameFr,
                    trades[task.TradeId].NameAr,
                    Quantity.Of(task.QuantityValue, task.Unit),
                    task.Status,
                    task.Progress,
                    task.CompletedOn,
                    task.PaidPercent,
                    task.PaidPercent >= 100,
                    lines.Where(item => item.Slip.Id != slip?.Id).Sum(item => item.Line.Percent),
                    price is { } value ? DecimalScale.Normalize(value) : null,
                    own is null
                        ? null
                        : new TaskOnPayslip(own.Percent, DecimalScale.Normalize(own.UnitPrice), DecimalScale.Normalize(own.Amount)),
                    lines
                        .Select(item => new TaskPaymentHistory(
                            item.Slip.Id,
                            MonthText.Of(item.Slip.Month),
                            item.Line.Progress,
                            item.Line.Percent,
                            DecimalScale.Normalize(item.Line.UnitPrice),
                            DecimalScale.Normalize(item.Line.Amount),
                            item.Slip.PaidOn,
                            item.Slip.PaidBy is { } by && users.TryGetValue(by, out var name) ? name : null))
                        .ToList());
            })
            // Les travaux termines d'abord, les plus anciens en tete.
            .OrderBy(item => item.IsPaid)
            .ThenBy(item => item.Status is WorkTaskStatus.Done or WorkTaskStatus.Accepted ? 0 : 1)
            .ThenBy(item => item.CompletedOn)
            .ThenBy(item => item.TaskNumber.Length)
            .ThenBy(item => item.TaskNumber, StringComparer.Ordinal)
            .ToList();

        return new PayrollTasksResponse(tierId, MonthText.Of(period.From), slip?.Version, slip?.IsPaid ?? false, items);
    }

    public async Task<TierPayResponse> SetSettingsAsync(Guid tierId, SetTierPayDto dto, CancellationToken cancellationToken = default)
    {
        var errors = new ErrorCollector();
        if (dto.Mode is null)
        {
            errors.Add("mode", "Choisir le paiement au mois ou à la tâche.");
        }
        else if (dto.Mode == PayMode.Monthly)
        {
            if (dto.MonthlySalary is not { } salary || salary <= 0 || !PayrollRules.IsAmount(salary))
            {
                errors.Add("monthlySalary", "Le salaire est obligatoire, supérieur à 0, 2 décimales au plus.");
            }
        }
        else
        {
            if (dto.TaskPayFrom is null)
            {
                errors.AddInvalidDate("taskPayFrom", "La date de début est obligatoire.");
            }

            if (dto.Rates.Select(rate => (rate.TradeId, rate.Unit)).Distinct().Count() != dto.Rates.Count)
            {
                errors.Add("rates", "Un seul prix par métier et par unité.");
            }

            if (dto.Rates.Any(rate => rate.Unit is null || rate.UnitPrice is not { } price || price <= 0 || !PayrollRules.IsAmount(price)))
            {
                errors.Add("rates", "Chaque prix a une unité et un montant supérieur à 0, 2 décimales au plus.");
            }
        }

        if (dto.Payment is { } payment)
        {
            if (dto.Mode != PayMode.PerTask)
            {
                errors.Add("payment", "Les tâches ne se paient qu'à la tâche.");
            }

            if (payment.Tasks.Select(task => task.TaskId).Distinct().Count() != payment.Tasks.Count)
            {
                errors.Add("payment.tasks", "Chaque tâche ne figure qu'une fois.");
            }

            if (payment.Tasks.Any(task => task.UnitPrice is not { } price || price <= 0 || !PayrollRules.IsAmount(price)))
            {
                errors.Add("payment.tasks", "Chaque tâche a un prix supérieur à 0, 2 décimales au plus.");
            }

            if (payment.Tasks.Any(task => task.Percent is not (>= 1 and <= 100) || task.Progress is < 0 or > 100))
            {
                errors.Add("payment.tasks", "La part payée va de 1 à 100 % et l'avancement de 0 à 100 %.");
            }
        }

        errors.ThrowIfAny();

        await WriteAsync(
            async () =>
            {
                var tier = await EnsureTierAsync(tierId, cancellationToken);
                if (tier.UserId is not null && dto.Mode != PayMode.Monthly)
                {
                    throw new Core.Exceptions.ValidationException("mode", "Un utilisateur se paie au mois.");
                }

                var tradeIds = dto.Mode == PayMode.PerTask ? dto.Rates.Select(rate => rate.TradeId).Distinct().ToList() : [];
                if (await db.Trades.CountAsync(trade => tradeIds.Contains(trade.Id), cancellationToken) != tradeIds.Count)
                {
                    throw new Core.Exceptions.ValidationException("rates", "Métier inconnu.");
                }

                var pay = await db.TierPays.Include(candidate => candidate.Rates)
                    .FirstOrDefaultAsync(candidate => candidate.TierId == tierId, cancellationToken);
                if (pay is null)
                {
                    pay = TierPay.Create(tierId);
                    db.TierPays.Add(pay);
                }
                else
                {
                    await ListRules.EnsureVersionAsync(pay, dto.Version ?? string.Empty, async () => await GetSettingsAsync(tierId, cancellationToken));
                    // Un changement des seuls prix doit aussi changer la version.
                    db.Entry(pay).State = EntityState.Modified;
                }

                var rates = dto.Mode == PayMode.PerTask
                    ? dto.Rates.Select(rate => new PayRate(rate.TradeId, rate.Unit!.Value, rate.UnitPrice!.Value)).ToList()
                    : [];
                pay.Set(dto.Mode!.Value, dto.MonthlySalary, dto.TaskPayFrom, rates);
                await db.SaveChangesAsync(cancellationToken);
                // Dans la meme transaction : si les taches sont refusees, le reglage ne change pas non plus.
                if (dto.Payment is { } chosen)
                {
                    await ApplyPaymentAsync(tierId, chosen, cancellationToken);
                }

                return true;
            },
            cancellationToken);

        return await GetSettingsAsync(tierId, cancellationToken);
    }

    public async Task<IReadOnlyList<PayslipResponse>> HistoryAsync(Guid tierId, CancellationToken cancellationToken = default)
    {
        await LoadTierAsync(tierId, cancellationToken);
        var slips = await db.Payslips.AsNoTracking().Include(slip => slip.Lines)
            .Where(slip => slip.TierId == tierId)
            .OrderByDescending(slip => slip.Month)
            .Take(HistorySize)
            .ToListAsync(cancellationToken);
        return await ToResponsesAsync(slips, cancellationToken);
    }

    public async Task<PayslipResponse> GetAsync(Guid payslipId, CancellationToken cancellationToken = default)
    {
        var slip = await db.Payslips.AsNoTracking().Include(candidate => candidate.Lines)
            .FirstOrDefaultAsync(candidate => candidate.Id == payslipId, cancellationToken)
            ?? throw new NotFoundException();
        return (await ToResponsesAsync([slip], cancellationToken))[0];
    }

    public async Task<PayslipResponse> CreateAsync(CreatePayslipDto dto, CancellationToken cancellationToken = default)
    {
        var period = PayableMonth(dto.Month);
        var id = await WriteAsync(
            async () =>
            {
                var existing = await db.Payslips.AsNoTracking()
                    .Where(slip => slip.TierId == dto.TierId && slip.Month == period.From)
                    .Select(slip => (Guid?)slip.Id)
                    .FirstOrDefaultAsync(cancellationToken);
                if (existing is { } found)
                {
                    return found;
                }

                await LoadTierAsync(dto.TierId, cancellationToken);
                var pay = await db.TierPays.AsNoTracking().Include(candidate => candidate.Rates)
                    .FirstOrDefaultAsync(candidate => candidate.TierId == dto.TierId, cancellationToken)
                    ?? throw new DomainRuleException(ErrorCodes.PaieNonConfiguree, "Réglez d'abord la paie de cette personne.");
                var tasks = (await PendingAsync([pay], period.To, dto.TierId, cancellationToken)).GetValueOrDefault(dto.TierId) ?? [];
                var defaults = await DefaultRatesAsync(cancellationToken);

                var slip = Payslip.Create(dto.TierId, period.From, pay.Mode, pay.MonthlySalary ?? 0m);
                slip.Apply(dto.AbsenceDays, dto.Bonus, dto.Deduction, dto.Note, await PriceAsync(pay, tasks, defaults, cancellationToken));
                db.Payslips.Add(slip);
                await db.SaveChangesAsync(cancellationToken);
                return slip.Id;
            },
            cancellationToken);

        return await GetAsync(id, cancellationToken);
    }

    public async Task<PayslipResponse> UpdateAsync(Guid payslipId, UpdatePayslipDto dto, CancellationToken cancellationToken = default)
    {
        await WriteAsync(
            async () =>
            {
                var slip = await LoadAsync(payslipId, cancellationToken);
                await ListRules.EnsureVersionAsync(slip, dto.Version, async () => await GetAsync(payslipId, cancellationToken));
                slip.EnsureUnpaid();

                slip.Apply(dto.AbsenceDays, dto.Bonus, dto.Deduction, dto.Note, null);
                await SaveSlipAsync(cancellationToken);
                return true;
            },
            cancellationToken);

        return await GetAsync(payslipId, cancellationToken);
    }

    public async Task<PayslipResponse> PayAsync(Guid payslipId, string version, DateOnly? paidOn, CancellationToken cancellationToken = default)
    {
        if (paidOn is not { } date || date > AlgeriaDate.Today(time))
        {
            throw new Core.Exceptions.ValidationException(
                "paidOn", "La date de paiement est obligatoire et ne peut pas être dans le futur.", ErrorCodes.DateInvalide);
        }

        await WriteAsync(
            async () =>
            {
                var slip = await LoadAsync(payslipId, cancellationToken);
                // Un second appui sur « payer » ne change rien.
                if (slip.IsPaid)
                {
                    return false;
                }

                // La version garantit que le montant paye est celui qui a ete lu.
                await ListRules.EnsureVersionAsync(slip, version, async () => await GetAsync(payslipId, cancellationToken));
                slip.MarkPaid(date, Actor);
                var shares = slip.Lines.ToDictionary(line => line.TaskId, line => line.Percent);
                var taskIds = shares.Keys.ToList();
                foreach (var task in await db.WorkTasks.Where(task => taskIds.Contains(task.Id)).ToListAsync(cancellationToken))
                {
                    task.RegisterPayment(shares[task.Id]);
                }

                await SaveSlipAsync(cancellationToken);
                return true;
            },
            cancellationToken);

        return await GetAsync(payslipId, cancellationToken);
    }

    public Task DeleteAsync(Guid payslipId, CancellationToken cancellationToken = default)
        => WriteAsync(
            async () =>
            {
                var slip = await db.Payslips.Include(candidate => candidate.Lines)
                    .FirstOrDefaultAsync(candidate => candidate.Id == payslipId, cancellationToken);
                if (slip is null)
                {
                    return false;
                }

                slip.EnsureUnpaid();
                // Les lignes sont effacees (les taches redeviennent a payer) ; la fiche reste, supprimee logiquement.
                db.PayslipLines.RemoveRange(slip.Lines);
                db.Payslips.Remove(slip);
                await db.SaveChangesAsync(cancellationToken);
                return true;
            },
            cancellationToken);

    public async Task<PayrollGenerationResponse> GenerateAsync(string? month, CancellationToken cancellationToken = default)
    {
        var period = PayableMonth(month);
        return await WriteAsync(
            async () =>
            {
                var done = await db.Payslips.Where(slip => slip.Month == period.From).Select(slip => slip.TierId).ToListAsync(cancellationToken);
                var settings = await db.TierPays.AsNoTracking().Include(pay => pay.Rates)
                    .Where(pay => !done.Contains(pay.TierId))
                    .ToListAsync(cancellationToken);
                var pending = await PendingAsync(settings, period.To, null, cancellationToken);
                var people = (await PeopleAsync(cancellationToken)).ToDictionary(person => person.Id);
                var defaults = await DefaultRatesAsync(cancellationToken);

                var created = 0;
                var skipped = new List<PayrollSkipped>();
                foreach (var pay in settings.Where(pay => people.ContainsKey(pay.TierId)).OrderBy(pay => people[pay.TierId].FullName, StringComparer.Ordinal))
                {
                    var person = people[pay.TierId];
                    var tasks = pending.GetValueOrDefault(pay.TierId) ?? [];
                    if (pay.Mode == PayMode.Monthly && !person.IsActive)
                    {
                        continue;
                    }

                    if (pay.Mode == PayMode.PerTask && (tasks.Count == 0 || tasks.Any(task => PriceFor(pay, task, defaults) is null)))
                    {
                        // Une personne partie sans rien a recevoir n'est pas signalee.
                        if (tasks.Count > 0 || person.IsActive)
                        {
                            skipped.Add(new PayrollSkipped(
                                pay.TierId, person.FullName, tasks.Count == 0 ? PayrollSkipReason.NoTask : PayrollSkipReason.MissingRate));
                        }

                        continue;
                    }

                    var slip = Payslip.Create(pay.TierId, period.From, pay.Mode, pay.MonthlySalary ?? 0m);
                    slip.Apply(0m, 0m, 0m, null, await PriceAsync(pay, tasks, defaults, cancellationToken));
                    db.Payslips.Add(slip);
                    created++;
                }

                await db.SaveChangesAsync(cancellationToken);
                return new PayrollGenerationResponse(created, skipped);
            },
            cancellationToken);
    }

    public async Task<PayrollBonusResponse> AddBonusAsync(string? month, decimal amount, Guid operationId, CancellationToken cancellationToken = default)
    {
        var period = PayableMonth(month);
        var errors = new ErrorCollector();
        if (amount <= 0 || !PayrollRules.IsAmount(amount))
        {
            errors.Add("amount", "La prime est supérieure à 0, 2 décimales au plus.");
        }

        if (operationId == Guid.Empty)
        {
            errors.Add("operationId", "Le champ est obligatoire.");
        }

        errors.ThrowIfAny();

        return await WriteAsync(
            async () =>
            {
                var slips = await db.Payslips.Include(slip => slip.Lines)
                    .Where(slip => slip.Month == period.From && slip.PaidOn == null)
                    .ToListAsync(cancellationToken);
                foreach (var slip in slips)
                {
                    slip.AddBonus(amount, operationId);
                }

                await SaveSlipAsync(cancellationToken);
                return new PayrollBonusResponse(slips.Count);
            },
            cancellationToken);
    }

    /// <summary>Met sur la fiche du mois exactement les taches choisies (sous le verrou de la paie).</summary>
    private async Task ApplyPaymentAsync(Guid tierId, TaskPaymentDto payment, CancellationToken cancellationToken)
    {
        var period = PayableMonth(payment.Month);
        var slip = await db.Payslips.Include(candidate => candidate.Lines)
            .FirstOrDefaultAsync(candidate => candidate.TierId == tierId && candidate.Month == period.From, cancellationToken);
        if (slip is not null)
        {
            slip.EnsureUnpaid();
        }

        // La version garantit que la liste remplacee est celle qui a ete lue.
        if (slip is null ? !string.IsNullOrEmpty(payment.SlipVersion) : slip.Version != payment.SlipVersion)
        {
            throw new ConflictException(await GetSettingsAsync(tierId, cancellationToken));
        }

        if (slip is { Mode: not PayMode.PerTask })
        {
            throw new DomainRuleException(
                ErrorCodes.PaieNonConfiguree, "La fiche de ce mois est au salaire : supprimez-la avant de payer des tâches.");
        }

        if (slip is null && payment.Tasks.Count == 0)
        {
            return;
        }

        var ids = payment.Tasks.Select(task => task.TaskId).ToList();
        var tasks = await db.WorkTasks.Include(task => task.Events)
            .Where(task => task.TierId == tierId && task.Status != WorkTaskStatus.Cancelled && ids.Contains(task.Id))
            .ToDictionaryAsync(task => task.Id, cancellationToken);
        if (tasks.Count != ids.Count)
        {
            throw new Core.Exceptions.ValidationException("payment.tasks", "Tâche inconnue ou annulée.");
        }

        var slipId = slip?.Id;
        var elsewhere = await db.PayslipLines
            .Where(line => ids.Contains(line.TaskId) && line.PayslipId != slipId)
            .GroupBy(line => line.TaskId)
            .Select(group => new { TaskId = group.Key, Percent = group.Sum(line => line.Percent) })
            .ToDictionaryAsync(item => item.TaskId, item => item.Percent, cancellationToken);

        var chosen = new List<PayslipTask>();
        foreach (var input in payment.Tasks)
        {
            var task = tasks[input.TaskId];
            if (input.Progress is { } progress && progress != task.Progress)
            {
                await SetProgressFromPayrollAsync(task, progress, cancellationToken);
            }

            var before = elsewhere.GetValueOrDefault(task.Id);
            var percent = input.Percent!.Value;
            if (before + percent > task.Progress)
            {
                throw new DomainRuleException(
                    ErrorCodes.PourcentageInvalide,
                    $"{task.Number} : au plus {Math.Max(0, task.Progress - before)} % à payer (avancement {task.Progress} %, déjà sur une fiche {before} %).");
            }

            chosen.Add(new PayslipTask(task.Id, task.QuantityValue, task.Unit, input.UnitPrice!.Value, task.Progress, percent, before));
        }

        if (slip is null)
        {
            slip = Payslip.Create(tierId, period.From, PayMode.PerTask, 0m);
            slip.Apply(0m, 0m, 0m, null, chosen);
            db.Payslips.Add(slip);
        }
        else
        {
            slip.Apply(slip.AbsenceDays, slip.Bonus, slip.Deduction, slip.Note, chosen);
            // Un changement des seules lignes doit aussi changer la version de la fiche.
            db.Entry(slip).Property(candidate => candidate.TaskAmount).IsModified = true;
        }

        await SaveSlipAsync(cancellationToken);
    }

    /// <summary>Saisir l'avancement depuis la paie demande les memes droits que depuis le chantier.</summary>
    private async Task SetProgressFromPayrollAsync(WorkTask task, int progress, CancellationToken cancellationToken)
    {
        if (!await permissions.HasAsync(Permissions.TasksUpdate, cancellationToken))
        {
            throw new ForbiddenException();
        }

        var site = await db.Sites.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Id == task.SiteId, cancellationToken)
            ?? throw new NotFoundException();
        site.EnsureWritable();
        task.SetProgress(progress, AlgeriaDate.Today(time), Actor, time.GetUtcNow());
    }

    private Task<T> WriteAsync<T>(Func<Task<T>> action, CancellationToken cancellationToken)
        => DbTransactions.RunAsync(
            db,
            async () =>
            {
                await AppLocks.AcquireAsync(db, Lock, cancellationToken);
                return await action();
            },
            cancellationToken);

    private async Task SaveSlipAsync(CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            throw new DomainRuleException(ErrorCodes.ErreurTemporaire, "La fiche vient d'être modifiée : relisez-la.");
        }
    }

    /// <summary>Un mois ne se paie pas a l'avance.</summary>
    private (DateOnly From, DateOnly To) PayableMonth(string? month)
    {
        var period = MonthText.Parse(month);
        return period.From <= AlgeriaDate.Today(time)
            ? period
            : throw new Core.Exceptions.ValidationException("month", "Ce mois n'a pas encore commencé.", ErrorCodes.DateInvalide);
    }

    private sealed record Person(Guid Id, string FullName, bool IsActive, PayrollPersonKind Kind);

    /// <summary>Ouvriers et comptes. Un compte pas encore regle porte son propre identifiant.</summary>
    private async Task<List<Person>> PeopleAsync(CancellationToken cancellationToken)
    {
        var tiers = await db.Tiers.AsNoTracking()
            .Select(tier => new { tier.Id, tier.FullName, tier.IsActive, tier.UserId })
            .ToListAsync(cancellationToken);
        var linked = tiers.Where(tier => tier.UserId is not null).ToDictionary(tier => tier.UserId!.Value, tier => tier.Id);
        var users = await db.Users.AsNoTracking()
            .Select(user => new { user.Id, user.FullName, user.IsActive })
            .ToListAsync(cancellationToken);

        return tiers.Where(tier => tier.UserId is null)
            .Select(tier => new Person(tier.Id, tier.FullName, tier.IsActive, PayrollPersonKind.Worker))
            .Concat(users.Select(user => new Person(
                linked.GetValueOrDefault(user.Id, user.Id), user.FullName, user.IsActive, PayrollPersonKind.User)))
            .ToList();
    }

    /// <summary>La personne, pour lecture : un compte pas encore regle est presente sans rien ecrire.</summary>
    private async Task<Tier> LoadTierAsync(Guid tierId, CancellationToken cancellationToken)
    {
        var tier = await db.Tiers.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Id == tierId, cancellationToken);
        var userId = tier is null ? tierId : tier.UserId;
        if (userId is not { } id)
        {
            return tier!;
        }

        var name = await db.Users.AsNoTracking().Where(user => user.Id == id).Select(user => user.FullName)
            .FirstOrDefaultAsync(cancellationToken)
            ?? throw new NotFoundException();
        if (tier is null)
        {
            return Tier.ForUser(id, name);
        }

        tier.Rename(name);
        return tier;
    }

    /// <summary>La personne, pour ecriture (sous le verrou de la paie) : cree ou renomme la fiche liee a un compte.</summary>
    private async Task<Tier> EnsureTierAsync(Guid tierId, CancellationToken cancellationToken)
    {
        var tier = await db.Tiers.FirstOrDefaultAsync(candidate => candidate.Id == tierId, cancellationToken);
        var userId = tier is null ? tierId : tier.UserId;
        if (userId is not { } id)
        {
            return tier!;
        }

        var name = await db.Users.AsNoTracking().Where(user => user.Id == id).Select(user => user.FullName)
            .FirstOrDefaultAsync(cancellationToken)
            ?? throw new NotFoundException();
        if (tier is null)
        {
            tier = Tier.ForUser(id, name);
            db.Tiers.Add(tier);
        }
        else
        {
            tier.Rename(name);
        }

        return tier;
    }

    private async Task<Dictionary<MeasureUnit, decimal>> DefaultRatesAsync(CancellationToken cancellationToken)
        => await db.UnitRates.AsNoTracking().ToDictionaryAsync(rate => rate.Unit, rate => rate.UnitPrice, cancellationToken);

    private async Task<Payslip> LoadAsync(Guid payslipId, CancellationToken cancellationToken)
        => await db.Payslips.Include(slip => slip.Lines).FirstOrDefaultAsync(slip => slip.Id == payslipId, cancellationToken)
            ?? throw new NotFoundException();

    private sealed record PendingTask(
        Guid TaskId, Guid TierId, Guid TradeId, decimal Quantity, MeasureUnit Unit, DateOnly CompletedOn, int PercentBefore, decimal? LastPrice);

    /// <summary>Le prix de la personne pour ce metier, sinon le prix par defaut de l'unite.</summary>
    private static decimal? RateOf(TierPay? pay, Guid tradeId, MeasureUnit unit, IReadOnlyDictionary<MeasureUnit, decimal> defaults)
        => pay?.PriceOf(tradeId, unit) ?? (defaults.TryGetValue(unit, out var price) ? price : null);

    /// <summary>Le prix deja convenu pour cette tache (dernier acompte), sinon le prix courant.</summary>
    private static decimal? PriceFor(TierPay? pay, PendingTask task, IReadOnlyDictionary<MeasureUnit, decimal> defaults)
        => task.LastPrice ?? RateOf(pay, task.TradeId, task.Unit, defaults);

    /// <summary>
    /// Taches a payer des personnes payees a la tache : terminees (ou receptionnees) entre leur date de debut et <paramref name="to"/>,
    /// dont une part n'est sur aucune fiche. Un travail saisi en retard est ainsi paye le mois suivant.
    /// </summary>
    private async Task<Dictionary<Guid, List<PendingTask>>> PendingAsync(
        IEnumerable<TierPay> settings, DateOnly to, Guid? tierId, CancellationToken cancellationToken)
    {
        var from = settings.Where(pay => pay.Mode == PayMode.PerTask).ToDictionary(pay => pay.TierId, pay => pay.TaskPayFrom!.Value);
        if (from.Count == 0)
        {
            return [];
        }

        var source = db.WorkTasks.AsNoTracking()
            .Where(task => (task.Status == WorkTaskStatus.Done || task.Status == WorkTaskStatus.Accepted) && task.CompletedOn <= to)
            .Where(task => db.PayslipLines.Where(line => line.TaskId == task.Id).Sum(line => line.Percent) < 100);
        if (tierId is { } only)
        {
            source = source.Where(task => task.TierId == only);
        }
        else
        {
            var ids = from.Keys.ToList();
            source = source.Where(task => ids.Contains(task.TierId));
        }

        var rows = await source
            .OrderBy(task => task.CompletedOn)
            .ThenBy(task => task.CreatedAt)
            .Select(task => new PendingTask(
                task.Id, task.TierId, task.TradeId, task.QuantityValue, task.Unit, task.CompletedOn!.Value, 0, null))
            .ToListAsync(cancellationToken);

        var pendingIds = rows.Select(task => task.TaskId).ToList();
        var earlier = (await (
                    from line in db.PayslipLines.AsNoTracking()
                    join slip in db.Payslips.AsNoTracking() on line.PayslipId equals slip.Id
                    where pendingIds.Contains(line.TaskId)
                    select new { line.TaskId, line.Percent, line.UnitPrice, slip.Month })
                .ToListAsync(cancellationToken))
            .ToLookup(line => line.TaskId);

        return rows
            .Select(task => task with
            {
                PercentBefore = earlier[task.TaskId].Sum(line => line.Percent),
                LastPrice = earlier[task.TaskId].OrderBy(line => line.Month).LastOrDefault()?.UnitPrice,
            })
            .Where(task => from.TryGetValue(task.TierId, out var start) && task.CompletedOn >= start)
            .GroupBy(task => task.TierId)
            .ToDictionary(group => group.Key, group => group.ToList());
    }

    private async Task<IReadOnlyList<PayslipTask>> PriceAsync(
        TierPay pay,
        IReadOnlyCollection<PendingTask> tasks,
        IReadOnlyDictionary<MeasureUnit, decimal> defaults,
        CancellationToken cancellationToken)
    {
        var missing = tasks.Where(task => PriceFor(pay, task, defaults) is null).Select(task => task.TradeId).Distinct().ToList();
        if (missing.Count > 0)
        {
            var names = await db.Trades.AsNoTracking()
                .Where(trade => missing.Contains(trade.Id))
                .Select(trade => trade.NameFr)
                .ToListAsync(cancellationToken);
            throw new DomainRuleException(
                ErrorCodes.TarifManquant, $"Il manque un prix unitaire pour : {string.Join(", ", names.Order(StringComparer.Ordinal))}.");
        }

        return tasks
            // Seul un travail termine est paye d'office : tout ce qui reste.
            .Select(task => new PayslipTask(
                task.TaskId, task.Quantity, task.Unit, PriceFor(pay, task, defaults)!.Value, 100, 100 - task.PercentBefore, task.PercentBefore))
            .ToList();
    }

    private async Task<TierPayResponse> ToSettingsAsync(Tier tier, TierPay? pay, CancellationToken cancellationToken)
    {
        var worked = await db.WorkTasks.AsNoTracking()
            .Where(task => task.TierId == tier.Id && task.Status != WorkTaskStatus.Cancelled)
            .Where(task => !db.PayslipLines.Any(line => line.TaskId == task.Id))
            .Select(task => new { task.TradeId, task.Unit })
            .Distinct()
            .ToListAsync(cancellationToken);
        var defaults = await DefaultRatesAsync(cancellationToken);
        var missing = worked.Where(item => RateOf(pay, item.TradeId, item.Unit, defaults) is null).ToList();
        var tradeIds = missing.Select(item => item.TradeId).Concat(pay?.Rates.Select(rate => rate.TradeId) ?? []).Distinct().ToList();
        var trades = await db.Trades.AsNoTracking()
            .Where(trade => tradeIds.Contains(trade.Id))
            .ToDictionaryAsync(trade => trade.Id, cancellationToken);

        return new TierPayResponse(
            tier.Id,
            tier.FullName,
            pay?.Mode,
            pay?.MonthlySalary,
            pay?.TaskPayFrom,
            (pay?.Rates ?? [])
                .Select(rate => new PayRateResponse(
                    rate.TradeId, trades[rate.TradeId].NameFr, trades[rate.TradeId].NameAr, rate.Unit, DecimalScale.Normalize(rate.UnitPrice)))
                .OrderBy(rate => rate.TradeNameFr, StringComparer.Ordinal)
                .ThenBy(rate => rate.Unit)
                .ToList(),
            missing
                .Select(item => new MissingRateResponse(item.TradeId, trades[item.TradeId].NameFr, trades[item.TradeId].NameAr, item.Unit))
                .OrderBy(rate => rate.TradeNameFr, StringComparer.Ordinal)
                .ThenBy(rate => rate.Unit)
                .ToList(),
            pay?.Version);
    }

    private async Task<List<PayslipResponse>> ToResponsesAsync(IReadOnlyCollection<Payslip> slips, CancellationToken cancellationToken)
    {
        var taskIds = slips.SelectMany(slip => slip.Lines).Select(line => line.TaskId).ToList();
        var tasks = await db.WorkTasks.AsNoTracking()
            .Where(task => taskIds.Contains(task.Id))
            .Select(task => new { task.Id, task.Number, task.SiteId, task.TradeId, task.CompletedOn })
            .ToDictionaryAsync(task => task.Id, cancellationToken);
        var siteIds = tasks.Values.Select(task => task.SiteId).Distinct().ToList();
        var sites = await db.Sites.AsNoTracking()
            .Where(site => siteIds.Contains(site.Id))
            .ToDictionaryAsync(site => site.Id, site => site.Name, cancellationToken);
        var tradeIds = tasks.Values.Select(task => task.TradeId).Distinct().ToList();
        var trades = await db.Trades.AsNoTracking()
            .Where(trade => tradeIds.Contains(trade.Id))
            .ToDictionaryAsync(trade => trade.Id, cancellationToken);
        var tierIds = slips.Select(slip => slip.TierId).Distinct().ToList();
        var people = (await PeopleAsync(cancellationToken))
            .Where(person => tierIds.Contains(person.Id))
            .ToDictionary(person => person.Id, person => person.FullName);
        var users = await directory.GetNamesAsync(
            slips.SelectMany(slip => new[] { slip.CreatedBy, slip.UpdatedBy, slip.PaidBy }.OfType<Guid>()),
            cancellationToken);

        string? NameOf(Guid? id) => id is { } key && users.TryGetValue(key, out var name) ? name : null;
        static decimal Clean(decimal value) => DecimalScale.Normalize(value);

        return slips
            .Select(slip => new PayslipResponse(
                slip.Id,
                slip.TierId,
                people.GetValueOrDefault(slip.TierId, string.Empty),
                MonthText.Of(slip.Month),
                slip.Mode,
                Clean(slip.BaseSalary),
                Clean(slip.AbsenceDays),
                Clean(slip.AbsenceAmount),
                Clean(slip.TaskAmount),
                Clean(slip.Bonus),
                Clean(slip.Deduction),
                Clean(slip.NetAmount),
                slip.Note,
                slip.IsPaid,
                slip.PaidOn,
                NameOf(slip.PaidBy),
                slip.Lines
                    .Select(line =>
                    {
                        var task = tasks[line.TaskId];
                        return new PayslipLineResponse(
                            line.TaskId,
                            task.Number,
                            task.SiteId,
                            sites.GetValueOrDefault(task.SiteId, string.Empty),
                            trades[task.TradeId].NameFr,
                            trades[task.TradeId].NameAr,
                            Quantity.Of(line.Quantity, line.Unit),
                            Clean(line.UnitPrice),
                            line.Progress,
                            line.Percent,
                            Clean(line.Amount),
                            task.CompletedOn);
                    })
                    .OrderBy(line => line.SiteName, StringComparer.Ordinal)
                    .ThenBy(line => line.TaskNumber.Length)
                    .ThenBy(line => line.TaskNumber, StringComparer.Ordinal)
                    .ToList(),
                slip.Version,
                slip.CreatedAt,
                NameOf(slip.CreatedBy),
                slip.UpdatedAt,
                NameOf(slip.UpdatedBy)))
            .ToList();
    }
}
