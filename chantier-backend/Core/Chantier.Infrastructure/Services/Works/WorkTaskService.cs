using Ardalis.Specification;
using Chantier.Core.Abstractions;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Entities.Works;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Paging;
using Chantier.Core.Sites;
using Chantier.Core.Specifications.Works;
using Chantier.Core.Validation;
using Chantier.Core.Works;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Chantier.Infrastructure.Services.Payroll;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Works;

/// <summary>
/// Taches d'un chantier et recapitulatif par personne. L'acces au chantier est deja controle par <c>[SiteScoped]</c> ; les taches
/// sont toujours lues par (chantier, identifiant). Un chantier archive est en lecture seule. Pas encore synchronise vers le telephone.
/// </summary>
public sealed class WorkTaskService(
    IRepositoryBase<WorkTask> tasks,
    ApplicationDbContext db,
    ISiteNumbering numbering,
    IUserDirectory directory,
    IUserPermissions permissions,
    ICurrentUser currentUser,
    TimeProvider time) : IWorkTaskService
{
    private const int MaxLines = 100;

    private Guid Actor => currentUser.Id ?? throw new NotFoundException();

    public async Task<PagedResult<WorkTaskResponse>> ListAsync(Guid siteId, WorkTaskListQuery query, CancellationToken cancellationToken = default)
    {
        _ = ListRules.Check(query.Page, query.PageSize, null, ["-createdAt"]);
        var period = ParseMonth(query.Month);
        var specification = new WorkTasksSearchSpecification(
            siteId, query.ZoneId, query.TierId, query.Status, period?.From, period?.To, query.Page, query.PageSize);

        var total = await tasks.CountAsync(specification, cancellationToken);
        var rows = await tasks.ListAsync(specification, cancellationToken);
        return new PagedResult<WorkTaskResponse>(await ToResponsesAsync(rows, cancellationToken), query.Page, query.PageSize, total);
    }

    public async Task<IReadOnlyList<WorkTaskResponse>> CreateAsync(Guid siteId, CreateWorkTasksDto dto, CancellationToken cancellationToken = default)
    {
        var errors = new ErrorCollector();
        var lines = dto.Lines;
        if (lines.Count is 0 or > MaxLines)
        {
            errors.Add("lines", $"De 1 à {MaxLines} zones.");
        }
        else if (lines.Select(line => line.ZoneId).Distinct().Count() != lines.Count)
        {
            errors.Add("lines", "Chaque zone n'apparaît qu'une fois.");
        }

        var clientIds = lines.Select(line => line.ClientId).OfType<Guid>().Where(id => id != Guid.Empty).ToList();
        if (clientIds.Distinct().Count() != clientIds.Count)
        {
            errors.Add("lines", "Chaque ligne a son propre identifiant.");
        }

        if (dto.PlannedDate is null)
        {
            errors.AddInvalidDate("plannedDate", "La date est obligatoire.");
        }

        CheckCompletionDate(dto.CompletedOn, errors);
        errors.ThrowIfAny();

        Task<List<WorkTask>> CreateOnceAsync() => DbTransactions.RunAsync(
            db,
            async () =>
            {
                // Les creations d'un chantier se mettent en file : l'idempotence est lue sous le verrou.
                await AppLocks.AcquireAsync(db, $"work-tasks:{siteId}", cancellationToken);
                var existing = clientIds.Count == 0
                    ? []
                    : (await tasks.ListAsync(new WorkTasksByClientIdsSpecification(siteId, clientIds), cancellationToken))
                        .ToDictionary(task => task.ClientId!.Value);
                var results = new List<WorkTask>(lines.Count);
                var fresh = lines.Where(line => line.ClientId is not { } id || !existing.ContainsKey(id)).ToList();

                if (fresh.Count > 0)
                {
                    await EnsureSiteWritableAsync(siteId, cancellationToken);
                    var unit = dto.Unit ?? throw new DomainRuleException(ErrorCodes.UniteObligatoire, "L'unité est obligatoire.");
                    await EnsureWorkerAsync(siteId, dto.TierId, dto.TradeId, cancellationToken);
                    await EnsureZonesAsync(siteId, fresh.Select(line => line.ZoneId).ToList(), cancellationToken);
                }

                foreach (var line in lines)
                {
                    if (line.ClientId is { } id && existing.TryGetValue(id, out var already))
                    {
                        results.Add(already);
                        continue;
                    }

                    var fields = new WorkTaskFields(
                        line.ZoneId, dto.TierId, dto.TradeId, line.Quantity ?? 0m, dto.Unit!.Value, dto.PlannedDate!.Value, dto.Note);
                    var number = await numbering.NextAsync(siteId, NumberPrefixes.Task, cancellationToken);
                    var clientId = line.ClientId == Guid.Empty ? null : line.ClientId;
                    var task = WorkTask.Create(siteId, number, clientId, fields, Actor, time.GetUtcNow());
                    if (dto.CompletedOn is { } completedOn)
                    {
                        task.Complete(completedOn, Actor, time.GetUtcNow());
                    }

                    db.WorkTasks.Add(task);
                    results.Add(task);
                }

                await db.SaveChangesAsync(cancellationToken);
                return results;
            },
            cancellationToken);

        List<WorkTask> created;
        try
        {
            created = await CreateOnceAsync();
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            // La personne vient d'etre affectee au chantier par un autre appel : rien n'a ete ecrit, on rejoue.
            db.ChangeTracker.Clear();
            created = await CreateOnceAsync();
        }

        return await ToResponsesAsync(created, cancellationToken);
    }

    public Task<WorkTaskResponse> UpdateAsync(Guid siteId, Guid taskId, UpdateWorkTaskDto dto, CancellationToken cancellationToken = default)
        => OutsidePayslipsAsync(taskId, () => ApplyUpdateAsync(siteId, taskId, dto, cancellationToken), cancellationToken);

    private async Task<WorkTaskResponse> ApplyUpdateAsync(Guid siteId, Guid taskId, UpdateWorkTaskDto dto, CancellationToken cancellationToken)
    {
        var task = await LoadAsync(siteId, taskId, cancellationToken);
        await ListRules.EnsureVersionAsync(task, dto.Version, async () => await ToResponseAsync(task, cancellationToken));
        await EnsureSiteWritableAsync(siteId, cancellationToken);
        task.EnsureEditable();
        await EnsureNotPaidAsync(taskId, cancellationToken);

        var errors = new ErrorCollector();
        if (dto.PlannedDate is null)
        {
            errors.AddInvalidDate("plannedDate", "La date est obligatoire.");
        }

        CheckCompletionDate(dto.CompletedOn, errors);
        errors.ThrowIfAny();
        var unit = dto.Unit ?? throw new DomainRuleException(ErrorCodes.UniteObligatoire, "L'unité est obligatoire.");

        // Seuls les changements sont controles : une tache garde une zone archivee ou une personne retiree depuis.
        if (dto.TierId != task.TierId || dto.TradeId != task.TradeId)
        {
            await EnsureWorkerAsync(siteId, dto.TierId, dto.TradeId, cancellationToken);
        }

        if (dto.ZoneId != task.ZoneId)
        {
            await EnsureZonesAsync(siteId, [dto.ZoneId], cancellationToken);
        }

        task.Update(
            new WorkTaskFields(dto.ZoneId, dto.TierId, dto.TradeId, dto.Quantity ?? 0m, unit, dto.PlannedDate!.Value, dto.Note),
            dto.CompletedOn);
        return await SaveAsync(siteId, task, cancellationToken);
    }

    public Task<WorkTaskResponse> StartAsync(Guid siteId, Guid taskId, CancellationToken cancellationToken = default)
        => TransitionAsync(siteId, taskId, task => task.Start(Actor, time.GetUtcNow()), cancellationToken);

    public async Task<WorkTaskResponse> CompleteAsync(Guid siteId, Guid taskId, DateOnly? completedOn, CancellationToken cancellationToken = default)
    {
        var errors = new ErrorCollector();
        if (completedOn is null)
        {
            errors.AddInvalidDate("completedOn", "La date de fin est obligatoire.");
        }

        CheckCompletionDate(completedOn, errors);
        errors.ThrowIfAny();
        return await TransitionAsync(siteId, taskId, task => task.Complete(completedOn!.Value, Actor, time.GetUtcNow()), cancellationToken);
    }

    public Task<WorkTaskResponse> SetProgressAsync(Guid siteId, Guid taskId, int progress, CancellationToken cancellationToken = default)
        => OutsidePayslipsAsync(
            taskId,
            () => TransitionAsync(
                siteId,
                taskId,
                task => task.SetProgress(progress, AlgeriaDate.Today(time), Actor, time.GetUtcNow()),
                cancellationToken,
                () => EnsureAbovePaidAsync(taskId, progress, cancellationToken)),
            cancellationToken);

    public Task<WorkTaskResponse> AcceptAsync(Guid siteId, Guid taskId, CancellationToken cancellationToken = default)
        => TransitionAsync(siteId, taskId, task => task.Accept(Actor, time.GetUtcNow()), cancellationToken);

    public async Task<WorkTaskResponse> CancelAsync(Guid siteId, Guid taskId, string? reason, CancellationToken cancellationToken = default)
    {
        var canCancelAccepted = await permissions.HasAsync(Permissions.TasksApprove, cancellationToken);
        return await OutsidePayslipsAsync(
            taskId,
            () => TransitionAsync(
                siteId,
                taskId,
                task => task.Cancel(reason, Actor, time.GetUtcNow(), canCancelAccepted),
                cancellationToken,
                () => EnsureNotPaidAsync(taskId, cancellationToken)),
            cancellationToken);
    }

    public async Task<IReadOnlyList<ZoneWorkerResponse>> ZoneWorkersAsync(Guid siteId, CancellationToken cancellationToken = default)
    {
        var rows = await db.WorkTasks.AsNoTracking()
            .Where(task => task.SiteId == siteId && task.Status != WorkTaskStatus.Cancelled)
            .OrderBy(task => task.CreatedAt)
            .ThenBy(task => task.Number)
            .ToListAsync(cancellationToken);
        var names = await WorkerNamesAsync(rows.Select(task => task.TierId), cancellationToken);
        var trades = await TradesAsync(rows.Select(task => task.TradeId), cancellationToken);

        return rows
            .Select(task => new ZoneWorkerResponse(
                task.ZoneId, task.Id, task.Number, task.TierId, names.GetValueOrDefault(task.TierId, string.Empty),
                task.TradeId, trades[task.TradeId].NameFr, trades[task.TradeId].NameAr,
                Quantity.Of(task.QuantityValue, task.Unit), task.Status, task.Progress))
            .ToList();
    }

    public async Task<WorkReportResponse> ReportAsync(Guid siteId, string? month, CancellationToken cancellationToken = default)
    {
        var period = ParseMonth(month);
        var source = db.WorkTasks.AsNoTracking()
            .Where(task => task.SiteId == siteId && (task.Status == WorkTaskStatus.Done || task.Status == WorkTaskStatus.Accepted));
        if (period is { } wanted)
        {
            source = source.Where(task => task.CompletedOn >= wanted.From && task.CompletedOn <= wanted.To);
        }

        var entries = await source
            .Select(task => new WorkEntry(task.TierId, task.TradeId, task.ZoneId, task.QuantityValue, task.Unit, task.Status))
            .ToListAsync(cancellationToken);
        var names = await WorkerNamesAsync(entries.Select(entry => entry.TierId), cancellationToken);
        var trades = await TradesAsync(entries.Select(entry => entry.TradeId), cancellationToken);
        var (workers, totals) = WorkReportCalculator.Build(
            entries,
            names,
            trades.ToDictionary(pair => pair.Key, pair => (pair.Value.NameFr, pair.Value.NameAr)));

        return new WorkReportResponse(siteId, period is null ? null : month!.Trim(), workers, totals);
    }

    private async Task<WorkTaskResponse> TransitionAsync(
        Guid siteId, Guid taskId, Action<WorkTask> change, CancellationToken cancellationToken, Func<Task>? check = null)
    {
        var task = await LoadAsync(siteId, taskId, cancellationToken);
        await EnsureSiteWritableAsync(siteId, cancellationToken);
        if (check is not null)
        {
            await check();
        }

        change(task);
        return await SaveAsync(siteId, task, cancellationToken);
    }

    /// <summary>
    /// Modification, annulation ou avancement : sous le verrou de la paie, pour qu'une tache ne change pas pendant qu'elle est mise
    /// sur une fiche.
    /// </summary>
    private Task<WorkTaskResponse> OutsidePayslipsAsync(Guid taskId, Func<Task<WorkTaskResponse>> action, CancellationToken cancellationToken)
        => DbTransactions.RunAsync(
            db,
            async () =>
            {
                await AppLocks.AcquireAsync(db, PayrollService.Lock, cancellationToken);
                return await action();
            },
            cancellationToken);

    private async Task EnsureNotPaidAsync(Guid taskId, CancellationToken cancellationToken)
    {
        if (await db.PayslipLines.AnyAsync(line => line.TaskId == taskId, cancellationToken))
        {
            throw new DomainRuleException(
                ErrorCodes.TacheDejaPayee, "Cette tâche est sur une fiche de paie : supprimez d'abord la fiche non payée.");
        }
    }

    private async Task EnsureAbovePaidAsync(Guid taskId, int progress, CancellationToken cancellationToken)
    {
        var onSlips = await db.PayslipLines.Where(line => line.TaskId == taskId).SumAsync(line => line.Percent, cancellationToken);
        if (progress >= 0 && progress < onSlips)
        {
            throw new DomainRuleException(
                ErrorCodes.PourcentageInvalide, $"L'avancement ne peut pas descendre sous la part déjà sur une fiche de paie ({onSlips} %).");
        }
    }

    private async Task<WorkTaskResponse> SaveAsync(Guid siteId, WorkTask task, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            // Modifiee entre-temps par un autre : rien n'est ecrit, l'etat courant est renvoye.
            db.ChangeTracker.Clear();
            throw new ConflictException(await ToResponseAsync(await LoadAsync(siteId, task.Id, cancellationToken), cancellationToken));
        }

        return await ToResponseAsync(task, cancellationToken);
    }

    private async Task<WorkTask> LoadAsync(Guid siteId, Guid taskId, CancellationToken cancellationToken)
        => await tasks.FirstOrDefaultAsync(new WorkTaskByIdSpecification(siteId, taskId), cancellationToken) ?? throw new NotFoundException();

    private async Task EnsureSiteWritableAsync(Guid siteId, CancellationToken cancellationToken)
    {
        var site = await db.Sites.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Id == siteId, cancellationToken)
            ?? throw new NotFoundException();
        site.EnsureWritable();
    }

    private async Task EnsureWorkerAsync(Guid siteId, Guid tierId, Guid tradeId, CancellationToken cancellationToken)
    {
        var tier = await db.Tiers.AsNoTracking().Include(candidate => candidate.Trades)
            .FirstOrDefaultAsync(candidate => candidate.Id == tierId && candidate.UserId == null, cancellationToken)
            ?? throw new Core.Exceptions.ValidationException("tierId", "Personne inconnue.");
        if (!tier.IsActive)
        {
            throw new DomainRuleException(ErrorCodes.TiersInactif, "Cette personne est désactivée.");
        }

        if (tier.Trades.All(link => link.TradeId != tradeId))
        {
            throw new DomainRuleException(ErrorCodes.MetierNonAttribue, "Cette personne n'a pas ce métier.");
        }

        await EnsureAssignedAsync(siteId, tierId, cancellationToken);
    }

    /// <summary>
    /// Confier un travail affecte la personne au chantier si elle ne l'est pas encore (elle reste affectee a ses autres chantiers).
    /// L'affectation est enregistree avec les taches : si la saisie est refusee, rien n'est ecrit.
    /// </summary>
    private async Task EnsureAssignedAsync(Guid siteId, Guid tierId, CancellationToken cancellationToken)
    {
        if (await db.SiteTiers.AnyAsync(link => link.SiteId == siteId && link.TierId == tierId, cancellationToken))
        {
            return;
        }

        if (!await permissions.HasAsync(Permissions.SiteTiersUpdate, cancellationToken))
        {
            throw new DomainRuleException(ErrorCodes.OuvrierNonAffecte, "Affectez d'abord cette personne au chantier.");
        }

        db.SiteTiers.Add(SiteTier.Create(siteId, tierId));
    }

    private async Task EnsureZonesAsync(Guid siteId, IReadOnlyCollection<Guid> zoneIds, CancellationToken cancellationToken)
    {
        var found = await db.Zones.AsNoTracking()
            .Where(zone => zone.SiteId == siteId && zoneIds.Contains(zone.Id))
            .ToListAsync(cancellationToken);
        if (found.Count != zoneIds.Count)
        {
            throw new DomainRuleException(ErrorCodes.ZoneHorsChantier, "Cette zone n'appartient pas à ce chantier.");
        }

        if (found.Any(zone => zone.IsArchived))
        {
            throw new DomainRuleException(ErrorCodes.ZoneArchivee, "Cette zone est archivée : aucune nouvelle tâche.");
        }
    }

    private void CheckCompletionDate(DateOnly? completedOn, ErrorCollector errors)
    {
        if (completedOn > AlgeriaDate.Today(time))
        {
            errors.AddInvalidDate("completedOn", "La date de fin ne peut pas être dans le futur.");
        }
    }

    /// <summary><c>null</c> = aucune limite.</summary>
    private static (DateOnly From, DateOnly To)? ParseMonth(string? month)
        => string.IsNullOrWhiteSpace(month) ? null : MonthText.Parse(month);

    private async Task<Dictionary<Guid, string>> WorkerNamesAsync(IEnumerable<Guid> tierIds, CancellationToken cancellationToken)
    {
        var ids = tierIds.Distinct().ToList();
        return await db.Tiers.AsNoTracking()
            .Where(tier => ids.Contains(tier.Id))
            .ToDictionaryAsync(tier => tier.Id, tier => tier.FullName, cancellationToken);
    }

    private async Task<Dictionary<Guid, Trade>> TradesAsync(IEnumerable<Guid> tradeIds, CancellationToken cancellationToken)
    {
        var ids = tradeIds.Distinct().ToList();
        return await db.Trades.AsNoTracking().Where(trade => ids.Contains(trade.Id)).ToDictionaryAsync(trade => trade.Id, cancellationToken);
    }

    private async Task<WorkTaskResponse> ToResponseAsync(WorkTask task, CancellationToken cancellationToken)
        => (await ToResponsesAsync([task], cancellationToken))[0];

    private async Task<List<WorkTaskResponse>> ToResponsesAsync(IReadOnlyCollection<WorkTask> rows, CancellationToken cancellationToken)
    {
        var zoneIds = rows.Select(task => task.ZoneId).Distinct().ToList();
        var zones = await db.Zones.AsNoTracking()
            .Where(zone => zoneIds.Contains(zone.Id))
            .ToDictionaryAsync(zone => zone.Id, cancellationToken);
        var workers = await WorkerNamesAsync(rows.Select(task => task.TierId), cancellationToken);
        var trades = await TradesAsync(rows.Select(task => task.TradeId), cancellationToken);
        var users = await directory.GetNamesAsync(
            rows.SelectMany(task => task.Events.Select(change => change.By)
                .Concat(new[] { task.CreatedBy, task.UpdatedBy }.OfType<Guid>())),
            cancellationToken);

        string? NameOf(Guid? id) => id is { } key && users.TryGetValue(key, out var name) ? name : null;
        var taskIds = rows.Select(task => task.Id).ToList();
        var paid = (await db.PayslipLines.AsNoTracking()
                .Where(line => taskIds.Contains(line.TaskId))
                .Select(line => line.TaskId)
                .Distinct()
                .ToListAsync(cancellationToken))
            .ToHashSet();

        return rows
            .Select(task => new WorkTaskResponse(
                task.Id,
                task.SiteId,
                task.ClientId,
                task.Number,
                ToZone(zones[task.ZoneId]),
                task.TierId,
                workers.GetValueOrDefault(task.TierId, string.Empty),
                task.TradeId,
                trades[task.TradeId].NameFr,
                trades[task.TradeId].NameAr,
                Quantity.Of(task.QuantityValue, task.Unit),
                task.PlannedDate,
                task.CompletedOn,
                task.Status,
                task.Progress,
                paid.Contains(task.Id),
                task.PaidPercent,
                task.Note,
                task.CancelReason,
                task.Events
                    .OrderBy(change => change.At)
                    .ThenBy(change => change.ToStatus)
                    // « Demarree » puis « 40 % » sont ecrits au meme instant.
                    .ThenBy(change => change.Progress)
                    .Select(change => new WorkTaskHistory(
                        change.FromStatus, change.ToStatus, change.Progress, change.Reason, NameOf(change.By), change.At))
                    .ToList(),
                task.Version,
                task.CreatedAt,
                NameOf(task.CreatedBy),
                task.UpdatedAt,
                NameOf(task.UpdatedBy)))
            .ToList();
    }

    internal static WorkTaskZone ToZone(Zone zone) => new(
        zone.Id, zone.Block, zone.Elevation, zone.RoomType, zone.RoomNumber, zone.RoomLabel,
        zone.Area is { } area ? DecimalScale.Normalize(area) : null);
}
