using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Paging;
using Chantier.Core.Sites;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>Lectures de la caisse, toujours a partir des caisses visibles (<see cref="CashAccess"/>) ; aucune ecriture.</summary>
public sealed class CashQueryService(
    ApplicationDbContext db,
    CashAccess access,
    CashProjector projector,
    IUserDirectory directory,
    IOptions<CashOptions> options) : ICashQueryService
{
    /// <summary>Dernieres depenses rejetees montrees sur la fiche d'une caisse.</summary>
    private const int RecentRejected = 10;

    private static readonly string[] HolderSorts = ["holderName", "-balance"];

    public async Task<CashMineResponse> MineAsync(bool includeClosed, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        var userId = access.UserId;
        var boxes = await (await access.VisibleBoxesAsync(cancellationToken)).AsNoTracking()
            .Where(box => box.HolderUserId == userId && (includeClosed || box.Status == CashBoxStatus.Open))
            .ToListAsync(cancellationToken);

        var items = await projector.BoxesAsync(boxes, cancellationToken);
        return new CashMineResponse(
            Ordered(items),
            boxes.Where(box => box.IsOpen).Sum(box => box.Balance));
    }

    public async Task<CashBoxDetailResponse> DetailAsync(Guid boxId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        var box = await (await access.VisibleBoxesAsync(cancellationToken)).AsNoTracking()
                .FirstOrDefaultAsync(candidate => candidate.Id == boxId, cancellationToken)
            ?? throw new NotFoundException();

        var pending = await db.CashTransfers.AsNoTracking()
            .Where(transfer => transfer.CashBoxId == boxId
                && (transfer.Status == CashTransferStatus.AwaitingConfirmation || transfer.Status == CashTransferStatus.Disputed))
            .OrderBy(transfer => transfer.CreatedAt)
            .ThenBy(transfer => transfer.Number)
            .ToListAsync(cancellationToken);
        var toComplete = await db.CashExpenses.AsNoTracking()
            .Where(expense => expense.CashBoxId == boxId && expense.Status == CashExpenseStatus.NeedsInfo)
            .OrderBy(expense => expense.Date)
            .ThenBy(expense => expense.CreatedAt)
            .ToListAsync(cancellationToken);
        var rejected = await db.CashExpenses.AsNoTracking()
            .Where(expense => expense.CashBoxId == boxId && expense.Status == CashExpenseStatus.Rejected)
            .OrderByDescending(expense => expense.ReviewedAt)
            .ThenByDescending(expense => expense.CreatedAt)
            .Take(RecentRejected)
            .ToListAsync(cancellationToken);

        CashClosureBlockers? blockers = null;
        if (box.IsOpen && await access.HasAsync(Permissions.CashBoxesManage, cancellationToken))
        {
            var toControl = await db.CashExpenses.AsNoTracking()
                .Where(expense => expense.CashBoxId == boxId
                    && (expense.Status == CashExpenseStatus.Submitted || expense.Status == CashExpenseStatus.NeedsInfo))
                .OrderBy(expense => expense.CreatedAt)
                .ThenBy(expense => expense.Number)
                .Select(expense => expense.Number)
                .ToListAsync(cancellationToken);
            blockers = new CashClosureBlockers(box.Balance, pending.Select(transfer => transfer.Number).ToList(), toControl);
        }

        return new CashBoxDetailResponse(
            await projector.BoxAsync(box, cancellationToken),
            await projector.TransfersAsync(pending, cancellationToken),
            await projector.ExpensesAsync(toComplete, cancellationToken),
            await projector.ExpensesAsync(rejected, cancellationToken),
            blockers);
    }

    public async Task<PagedResult<CashLedgerLine>> LedgerAsync(Guid boxId, CashLedgerQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        var filter = CheckLedgerQuery(query);
        var box = await (await access.VisibleBoxesAsync(cancellationToken)).AsNoTracking()
                .FirstOrDefaultAsync(candidate => candidate.Id == boxId, cancellationToken)
            ?? throw new NotFoundException();

        // Le solde apres chaque ligne se calcule sur le journal complet de la caisse, avant les filtres.
        var transfers = await db.CashTransfers.AsNoTracking().Where(transfer => transfer.CashBoxId == boxId).ToListAsync(cancellationToken);
        var expenses = await db.CashExpenses.AsNoTracking().Where(expense => expense.CashBoxId == boxId).ToListAsync(cancellationToken);
        var entries = transfers.Select(transfer => new JournalEntry(transfer))
            .Concat(expenses.Select(expense => new JournalEntry(expense)));

        var matching = CashLedger.Build(entries)
            .Where(line => filter(line.Entry))
            .Reverse()
            .ToList();
        var page = matching.Skip((int)Math.Min((long)(query.Page - 1) * query.PageSize, int.MaxValue)).Take(query.PageSize).ToList();

        // Marques, categories et doublons : pour la page seulement.
        var pageExpenses = page.Select(line => line.Entry.Expense).OfType<CashExpense>().ToList();
        var categoryIds = pageExpenses.Select(expense => expense.CategoryId).Distinct().ToList();
        var categories = await db.CashCategories.AsNoTracking()
            .Where(category => categoryIds.Contains(category.Id))
            .ToDictionaryAsync(category => category.Id, cancellationToken);
        var duplicatedExpenses = await projector.DuplicatedExpensesAsync(
            pageExpenses.Select(expense => new CashExpenseCandidate(expense.Id, expense.CashBoxId, expense.Status, expense.Fingerprint())).ToList(),
            cancellationToken);
        var duplicatedFundings = await projector.DuplicatedFundingsAsync([boxId], cancellationToken);

        var items = page.Select(line =>
        {
            if (line.Entry.Expense is { } expense)
            {
                var category = categories[expense.CategoryId];
                var marks = CashMarks.ForExpense(
                    new CashExpenseMarkInput(
                        expense.Status, expense.Amount, expense.Date, expense.IsOverdraft, expense.NoProofReasonCode, expense.PhotoCount,
                        expense.PendingPhotoCount, box.OpenedOn, AlgeriaDate.Of(expense.ClientCreatedAt ?? expense.CreatedAt)),
                    options.Value,
                    duplicatedExpenses.Contains(expense.Id));
                return new CashLedgerLine(
                    CashLedgerKind.Expense, expense.Id, expense.Number, expense.Date, category.Id, category.NameFr, category.NameAr,
                    expense.BeneficiaryName, expense.Amount, line.Entry.Effect, line.BalanceAfter, expense.Status.ToString(), marks, expense.CreatedAt);
            }

            var transfer = line.Entry.Transfer!;
            return new CashLedgerLine(
                Kind(transfer), transfer.Id, transfer.Number, transfer.Date, null, null, null, null, transfer.Amount, line.Entry.Effect,
                line.BalanceAfter, transfer.Status.ToString(),
                duplicatedFundings.Contains(transfer.Id) ? [CashExpenseMark.PossibleDuplicate] : [], transfer.CreatedAt);
        }).ToList();

        return new PagedResult<CashLedgerLine>(items, query.Page, query.PageSize, matching.Count);
    }

    public async Task<CashHoldersResponse> HoldersAsync(CashHoldersQuery query, CancellationToken cancellationToken = default)
    {
        await RequireOverviewAsync(cancellationToken);
        var sort = ListRules.Check(query.Page, query.PageSize, query.Sort, HolderSorts);

        var source = (await access.VisibleBoxesAsync(cancellationToken)).AsNoTracking();
        if (query.SiteId is { } siteId)
        {
            source = source.Where(box => box.SiteId == siteId);
        }

        if (!query.IncludeClosed)
        {
            source = source.Where(box => box.Status == CashBoxStatus.Open);
        }

        // Quelques dizaines de chefs et quelques centaines de caisses : une lecture, des sommes en memoire.
        var boxes = await source.ToListAsync(cancellationToken);
        var names = await directory.GetNamesAsync(boxes.Select(box => box.HolderUserId), cancellationToken);
        var holders = boxes.GroupBy(box => box.HolderUserId)
            .Select(group => new { UserId = group.Key, Name = names.GetValueOrDefault(group.Key) ?? string.Empty, Boxes = group.ToList() });
        var ordered = sort == "-balance"
            ? holders.OrderByDescending(holder => holder.Boxes.Sum(box => box.Balance)).ThenBy(holder => NameNormalizer.Normalize(holder.Name), StringComparer.Ordinal).ThenBy(holder => holder.UserId)
            : holders.OrderBy(holder => NameNormalizer.Normalize(holder.Name), StringComparer.Ordinal).ThenBy(holder => holder.UserId);
        var all = ordered.ToList();
        var page = all.Skip((int)Math.Min((long)(query.Page - 1) * query.PageSize, int.MaxValue)).Take(query.PageSize).ToList();

        var responses = (await projector.BoxesAsync(page.SelectMany(holder => holder.Boxes).ToList(), cancellationToken))
            .ToLookup(box => box.HolderUserId);
        var items = page.Select(holder =>
        {
            var totals = CashHolderTotals.Of(holder.Boxes);
            var lines = Ordered(responses[holder.UserId]);
            return new CashHolderResponse(
                holder.UserId, holder.Name, totals.OpenBoxCount, totals.ReceivedAmount, totals.ReturnedAmount, totals.SpentAmount, totals.Balance,
                totals.Available, totals.ToControlCount, totals.ToControlAmount, totals.RejectedAmount,
                // Une caisse negative marque la ligne du chef meme quand son total est positif (CA-CAI-008.2).
                lines.SelectMany(box => box.Marks).Distinct().Order().ToList(),
                lines);
        }).ToList();

        return new CashHoldersResponse(items, query.Page, query.PageSize, all.Count, CashHolderTotals.Of(boxes));
    }

    public async Task<CashFiltersResponse> FiltersAsync(CancellationToken cancellationToken = default)
    {
        await RequireOverviewAsync(cancellationToken);
        var pairs = await (await access.VisibleBoxesAsync(cancellationToken)).AsNoTracking()
            .Select(box => new { box.HolderUserId, box.SiteId })
            .Distinct()
            .ToListAsync(cancellationToken);
        var names = await directory.GetNamesAsync(pairs.Select(pair => pair.HolderUserId), cancellationToken);

        return new CashFiltersResponse(
            names.Select(name => new CashPersonRef(name.Key, name.Value))
                .OrderBy(person => NameNormalizer.Normalize(person.FullName), StringComparer.Ordinal)
                .ThenBy(person => person.UserId)
                .ToList(),
            await projector.SiteRefsAsync(pairs.Select(pair => pair.SiteId), cancellationToken));
    }

    public async Task<CashEligibleHoldersResponse> EligibleHoldersAsync(CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesManage, cancellationToken);

        var free = await (
                from member in db.SiteMembers.AsNoTracking()
                join user in db.Users on member.UserId equals user.Id
                join site in db.Sites on member.SiteId equals site.Id
                where user.IsActive
                    && site.ArchivedAt == null
                    && db.UserRoles.Any(link => link.UserId == user.Id
                        && db.Roles.Any(role => role.Id == link.RoleId && role.Name == RoleNames.ChefChantier))
                    && !db.CashBoxes.Any(box => box.SiteId == member.SiteId && box.HolderUserId == member.UserId && box.Status == CashBoxStatus.Open)
                select new { UserId = user.Id, user.FullName, SiteId = site.Id, site.Code, site.Name, site.NameAr })
            .ToListAsync(cancellationToken);

        return new CashEligibleHoldersResponse(free
            .GroupBy(row => (row.UserId, row.FullName))
            .OrderBy(group => NameNormalizer.Normalize(group.Key.FullName), StringComparer.Ordinal)
            .ThenBy(group => group.Key.UserId)
            .Select(group => new CashEligibleHolder(
                group.Key.UserId,
                group.Key.FullName,
                group.OrderBy(row => row.Code, StringComparer.Ordinal).Select(row => new CashSiteRef(row.SiteId, row.Code, row.Name, row.NameAr)).ToList()))
            .ToList());
    }

    public async Task<ItemsResponse<CashCategoryResponse>> CategoriesAsync(bool includeInactive, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        var categories = await db.CashCategories.AsNoTracking()
            .Where(category => includeInactive || category.IsActive)
            .OrderBy(category => category.SortOrder)
            .ThenBy(category => category.NameFr)
            .ToListAsync(cancellationToken);
        return new ItemsResponse<CashCategoryResponse>(categories.Select(CashCategoryResponse.From).ToList());
    }

    public async Task<CashDuplicateCheckResponse> CheckAsync(CashDuplicateQuery query, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(Permissions.CashBoxesUse, cancellationToken);

        var errors = new ErrorCollector();
        if (query.Date is null)
        {
            errors.AddInvalidDate("date", "La date est obligatoire.");
        }

        if (query.Amount is not null)
        {
            CashRules.CheckAmount(query.Amount, "amount", errors);
        }

        var beneficiary = CashRules.CheckText(query.BeneficiaryName, CashRules.BeneficiaryMaxLength, "beneficiaryName", errors);
        errors.ThrowIfAny();
        var date = query.Date!.Value;

        // Toutes MES caisses, et elles seules (H-CAI-24).
        var userId = access.UserId;
        var mine = (await access.VisibleBoxesAsync(cancellationToken)).Where(box => box.HolderUserId == userId).Select(box => box.Id);
        var live = db.CashExpenses.AsNoTracking()
            .Where(expense => mine.Contains(expense.CashBoxId)
                && expense.Status != CashExpenseStatus.Cancelled
                && (query.ExcludeExpenseId == null || expense.Id != query.ExcludeExpenseId));

        var duplicates = new List<CashDuplicateItem>();
        if (query.Amount is { } amount && query.CategoryId is { } categoryId)
        {
            var candidates = await live
                .Where(expense => expense.Date == date && expense.Amount == amount && expense.CategoryId == categoryId)
                .Join(db.Sites, expense => expense.SiteId, site => site.Id, (expense, site) => new { Expense = expense, site.Code })
                .ToListAsync(cancellationToken);

            // La personne choisie se compare aussi par son nom aux beneficiaires saisis librement.
            if (beneficiary is null && query.TierId is { } person && candidates.Count > 0)
            {
                beneficiary = await db.Tiers.AsNoTracking().Where(tier => tier.Id == person).Select(tier => tier.FullName).FirstOrDefaultAsync(cancellationToken);
            }

            var wanted = new CashExpenseFingerprint(amount, date, categoryId, query.TierId, beneficiary);
            duplicates = candidates
                .Where(candidate => CashDuplicates.IsPossibleDuplicate(wanted, candidate.Expense.Fingerprint()))
                .OrderBy(candidate => candidate.Expense.CreatedAt)
                .Select(candidate => new CashDuplicateItem(
                    candidate.Expense.Id, candidate.Expense.CashBoxId, candidate.Code, candidate.Expense.Number, candidate.Expense.Amount,
                    candidate.Expense.Date))
                .ToList();
        }

        decimal? advances = null;
        if (query.TierId is { } tierId)
        {
            var from = new DateOnly(date.Year, date.Month, 1);
            var to = from.AddMonths(1).AddDays(-1);
            advances = await live
                .Where(expense => expense.TierId == tierId && expense.Date >= from && expense.Date <= to && expense.Status != CashExpenseStatus.Rejected)
                .SumAsync(expense => expense.Amount, cancellationToken);
        }

        return new CashDuplicateCheckResponse(duplicates, advances);
    }

    // --- Outils ---

    /// <summary>Vue d'ensemble : tout voir ou controler (un chef n'a que « Mes caisses »).</summary>
    private async Task RequireOverviewAsync(CancellationToken cancellationToken)
    {
        await access.RequireAsync(Permissions.CashBoxesView, cancellationToken);
        if (!await access.HasAsync(Permissions.CashBoxesViewAll, cancellationToken)
            && !await access.HasAsync(Permissions.CashExpensesControl, cancellationToken))
        {
            throw new ForbiddenException();
        }
    }

    private static List<CashBoxResponse> Ordered(IEnumerable<CashBoxResponse> boxes)
        => boxes.OrderBy(box => box.Status).ThenBy(box => box.SiteCode, StringComparer.Ordinal).ThenBy(box => box.Number, StringComparer.Ordinal).ToList();

    private static CashLedgerKind Kind(CashTransfer transfer)
        => transfer.Kind == CashTransferKind.Funding ? CashLedgerKind.Funding : CashLedgerKind.Return;

    /// <summary>Controle les filtres du journal et renvoie le predicat qui les applique (400 par champ).</summary>
    private static Func<JournalEntry, bool> CheckLedgerQuery(CashLedgerQuery query)
    {
        ListRules.Check(query.Page, query.PageSize, null, [string.Empty]);

        var errors = new ErrorCollector();
        if (query.Status is { Length: > 0 } status
            && !Enum.GetNames<CashExpenseStatus>().Contains(status)
            && !Enum.GetNames<CashTransferStatus>().Contains(status))
        {
            errors.Add("status", "Statut inconnu.");
        }

        if (query.From is { } start && query.To is { } end && start > end)
        {
            errors.AddInvalidDate("to", "La fin de la période précède son début.");
        }

        errors.ThrowIfAny();
        (DateOnly From, DateOnly To)? month = query.Month is { Length: > 0 } text ? MonthText.Parse(text) : null;

        return entry => (month is not { } period || (entry.Date >= period.From && entry.Date <= period.To))
            && (query.From is not { } from || entry.Date >= from)
            && (query.To is not { } to || entry.Date <= to)
            && (query.Kind is not { } kind || entry.LedgerKind == kind)
            && (query.CategoryId is not { } category || entry.Expense?.CategoryId == category)
            && (string.IsNullOrEmpty(query.Status) || entry.Status == query.Status)
            // « Sans reçu » : un motif et aucune photo recue, comme la marque.
            && (query.NoProof != true || entry.Expense is { Status: not CashExpenseStatus.Cancelled, NoProofReasonCode: not null, PhotoCount: 0 });
    }

    private sealed class JournalEntry : ICashLedgerEntry
    {
        public JournalEntry(CashTransfer transfer)
        {
            Transfer = transfer;
            (Id, Date, CreatedAt) = (transfer.Id, transfer.Date, transfer.CreatedAt);
            Effect = CashLedger.Effect(transfer.Kind, transfer.Status, transfer.Amount);
            LedgerKind = CashQueryService.Kind(transfer);
            Status = transfer.Status.ToString();
        }

        public JournalEntry(CashExpense expense)
        {
            Expense = expense;
            (Id, Date, CreatedAt) = (expense.Id, expense.Date, expense.CreatedAt);
            Effect = CashLedger.Effect(expense.Status, expense.Amount);
            LedgerKind = CashLedgerKind.Expense;
            Status = expense.Status.ToString();
        }

        public CashTransfer? Transfer { get; }

        public CashExpense? Expense { get; }

        public Guid Id { get; }

        public DateOnly Date { get; }

        public DateTimeOffset CreatedAt { get; }

        public decimal Effect { get; }

        public CashLedgerKind LedgerKind { get; }

        public string Status { get; }
    }
}
