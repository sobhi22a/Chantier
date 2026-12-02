using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Materials;
using Chantier.Core.Sites;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>Depense candidate a la marque « Doublon possible ».</summary>
public sealed record CashExpenseCandidate(Guid Id, Guid CashBoxId, CashExpenseStatus Status, CashExpenseFingerprint Fingerprint);

/// <summary>
/// Seul constructeur des reponses de la caisse (mapping explicite, requetes groupees : aucun N+1). Il ne controle aucun droit : les appelants
/// ne lui donnent que des lignes deja filtrees par <see cref="CashAccess"/>.
/// </summary>
public sealed class CashProjector(ApplicationDbContext db, IUserDirectory directory, IOptions<CashOptions> options)
{
    private sealed record SiteInfo(Guid Id, string Code, string Name, string? NameAr);

    public async Task<CashBoxResponse> BoxAsync(CashBox box, CancellationToken cancellationToken)
        => (await BoxesAsync([box], cancellationToken))[0];

    public async Task<List<CashBoxResponse>> BoxesAsync(IReadOnlyCollection<CashBox> boxes, CancellationToken cancellationToken)
    {
        if (boxes.Count == 0)
        {
            return [];
        }

        var sites = await SitesAsync(boxes.Select(box => box.SiteId), cancellationToken);
        var names = await directory.GetNamesAsync(
            boxes.SelectMany(box => new Guid?[] { box.HolderUserId, box.CreatedBy, box.ClosedBy }.OfType<Guid>()), cancellationToken);
        var holderIds = boxes.Select(box => box.HolderUserId).Distinct().ToList();
        var active = (await db.Users.AsNoTracking()
                .Where(user => holderIds.Contains(user.Id) && user.IsActive)
                .Select(user => user.Id)
                .ToListAsync(cancellationToken))
            .ToHashSet();

        return boxes.Select(box =>
        {
            var site = sites[box.SiteId];
            return new CashBoxResponse(
                box.Id, box.ClientId, box.Number, box.SiteId, site.Code, site.Name, site.NameAr,
                box.HolderUserId, names.GetValueOrDefault(box.HolderUserId) ?? string.Empty,
                box.Status, box.OpenedOn, box.ClosedAt, Name(names, box.ClosedBy), box.LowBalanceThreshold,
                box.Balance, box.Available, box.PendingFundingAmount, box.PendingReturnAmount, box.ReceivedAmount, box.ReturnedAmount,
                box.SpentAmount, box.ToControlCount, box.ToControlAmount, box.RejectedAmount, box.LastHolderOperationAt,
                CashMarks.ForBox(
                    box.Status, box.Balance, box.LowBalanceThreshold, box.OverdraftCount, box.PendingFundingAmount, box.PendingReturnAmount,
                    active.Contains(box.HolderUserId)),
                box.Version, box.CreatedAt, Name(names, box.CreatedBy));
        }).ToList();
    }

    public async Task<CashTransferResponse> TransferAsync(CashTransfer transfer, CancellationToken cancellationToken)
        => (await TransfersAsync([transfer], cancellationToken))[0];

    public async Task<List<CashTransferResponse>> TransfersAsync(IReadOnlyCollection<CashTransfer> transfers, CancellationToken cancellationToken)
    {
        if (transfers.Count == 0)
        {
            return [];
        }

        var sites = await SitesAsync(transfers.Select(transfer => transfer.SiteId), cancellationToken);
        var names = await directory.GetNamesAsync(
            transfers.SelectMany(transfer => new Guid?[] { transfer.CreatedBy, transfer.DecidedBy, transfer.CancelledBy }.OfType<Guid>()),
            cancellationToken);
        var duplicated = await DuplicatedFundingsAsync(transfers.Select(transfer => transfer.CashBoxId), cancellationToken);

        return transfers.Select(transfer => new CashTransferResponse(
            transfer.Id, transfer.ClientId, transfer.ClientCreatedAt, transfer.CashBoxId, transfer.SiteId, sites[transfer.SiteId].Code,
            transfer.Kind, transfer.Number, transfer.Amount, transfer.Date, transfer.PaymentMode, transfer.Reference, transfer.Note,
            transfer.Status, transfer.ObservedByDirection,
            transfer.DisputeReasonCode is { } reason
                ? new CashDisputeResponse(reason, transfer.DisputeNote, transfer.ReceivedAmount, Name(names, transfer.DecidedBy), transfer.DecidedAt!.Value)
                : null,
            transfer.Status == CashTransferStatus.Confirmed ? transfer.DecidedAt : null,
            transfer.Status == CashTransferStatus.Confirmed ? Name(names, transfer.DecidedBy) : null,
            transfer.CancelledAt is { } cancelledAt
                ? new CashCancellationResponse(null, transfer.CancelReason, Name(names, transfer.CancelledBy), cancelledAt)
                : null,
            duplicated.Contains(transfer.Id) ? [CashTransferMark.PossibleDuplicate] : [],
            transfer.Version, transfer.CreatedAt, Name(names, transfer.CreatedBy))).ToList();
    }

    /// <summary>Alimentations « doublon possible » des caisses donnees (calculees a la lecture).</summary>
    public async Task<IReadOnlySet<Guid>> DuplicatedFundingsAsync(IEnumerable<Guid> boxIds, CancellationToken cancellationToken)
    {
        var ids = boxIds.Distinct().ToList();
        var fundings = await db.CashTransfers.AsNoTracking()
            .Where(transfer => ids.Contains(transfer.CashBoxId) && transfer.Kind == CashTransferKind.Funding && transfer.Status != CashTransferStatus.Cancelled)
            .Select(transfer => new { transfer.Id, transfer.CashBoxId, transfer.Amount, transfer.Date, transfer.Status })
            .ToListAsync(cancellationToken);

        return CashDuplicates.DuplicatedFundings(fundings.Select(funding => (funding.Id, funding.CashBoxId, funding.Amount, funding.Date, funding.Status)));
    }

    public async Task<List<CashExpenseResponse>> ExpensesAsync(IReadOnlyCollection<CashExpense> expenses, CancellationToken cancellationToken)
    {
        if (expenses.Count == 0)
        {
            return [];
        }

        var boxIds = expenses.Select(expense => expense.CashBoxId).Distinct().ToList();
        var boxes = await db.CashBoxes.AsNoTracking()
            .Where(box => boxIds.Contains(box.Id))
            .Select(box => new { box.Id, box.HolderUserId, box.OpenedOn })
            .ToDictionaryAsync(box => box.Id, cancellationToken);
        var sites = await SitesAsync(expenses.Select(expense => expense.SiteId), cancellationToken);
        var categoryIds = expenses.Select(expense => expense.CategoryId).Distinct().ToList();
        var categories = await db.CashCategories.AsNoTracking()
            .Where(category => categoryIds.Contains(category.Id))
            .ToDictionaryAsync(category => category.Id, cancellationToken);
        var names = await directory.GetNamesAsync(
            expenses.SelectMany(expense => new Guid?[] { expense.CreatedBy, expense.UpdatedBy, expense.ReviewedBy, expense.CancelledBy }.OfType<Guid>())
                .Concat(boxes.Values.Select(box => box.HolderUserId)),
            cancellationToken);
        var duplicated = await DuplicatedExpensesAsync(
            expenses.Select(expense => new CashExpenseCandidate(expense.Id, expense.CashBoxId, expense.Status, expense.Fingerprint())).ToList(),
            cancellationToken);
        var moved = await MovedRefsAsync(expenses, cancellationToken);

        return expenses.Select(expense =>
        {
            var box = boxes[expense.CashBoxId];
            var category = categories[expense.CategoryId];
            var marks = CashMarks.ForExpense(
                new CashExpenseMarkInput(
                    expense.Status, expense.Amount, expense.Date, expense.IsOverdraft, expense.NoProofReasonCode, expense.PhotoCount,
                    expense.PendingPhotoCount, box.OpenedOn, AlgeriaDate.Of(expense.ClientCreatedAt ?? expense.CreatedAt)),
                options.Value,
                duplicated.Contains(expense.Id));

            return new CashExpenseResponse
            {
                Id = expense.Id,
                ClientId = expense.ClientId,
                ClientCreatedAt = expense.ClientCreatedAt,
                CashBoxId = expense.CashBoxId,
                SiteId = expense.SiteId,
                SiteCode = sites[expense.SiteId].Code,
                HolderUserId = box.HolderUserId,
                HolderName = names.GetValueOrDefault(box.HolderUserId) ?? string.Empty,
                Number = expense.Number,
                Amount = expense.Amount,
                Date = expense.Date,
                CategoryId = expense.CategoryId,
                CategoryNameFr = category.NameFr,
                CategoryNameAr = category.NameAr,
                TierId = expense.TierId,
                BeneficiaryName = expense.BeneficiaryName,
                Note = expense.Note,
                NoProofReasonCode = expense.NoProofReasonCode,
                Status = expense.Status,
                Review = expense.ReviewedAt is { } reviewedAt
                    ? new CashReviewResponse(expense.ReviewReasonCode, expense.ReviewNote, Name(names, expense.ReviewedBy), reviewedAt)
                    : null,
                HolderReply = expense.HolderReply,
                Cancellation = expense.CancelledAt is { } cancelledAt
                    ? new CashCancellationResponse(expense.CancelReasonCode, expense.CancelNote, Name(names, expense.CancelledBy), cancelledAt)
                    : null,
                MovedTo = expense.MovedToExpenseId is { } movedTo ? moved.GetValueOrDefault(movedTo) : null,
                MovedFrom = expense.MovedFromExpenseId is { } movedFrom ? moved.GetValueOrDefault(movedFrom) : null,
                PhotoCount = expense.PhotoCount,
                PendingPhotoCount = expense.PendingPhotoCount,
                Marks = marks,
                Version = expense.Version,
                CreatedAt = expense.CreatedAt,
                CreatedByName = Name(names, expense.CreatedBy),
                UpdatedAt = expense.UpdatedAt,
                UpdatedByName = Name(names, expense.UpdatedBy),
            };
        }).ToList();
    }

    /// <summary>Les depenses liees par un changement de caisse : numero, caisse et code du chantier de l'autre depense.</summary>
    private async Task<Dictionary<Guid, CashMovedRef>> MovedRefsAsync(IReadOnlyCollection<CashExpense> expenses, CancellationToken cancellationToken)
    {
        var ids = expenses.SelectMany(expense => new Guid?[] { expense.MovedToExpenseId, expense.MovedFromExpenseId }.OfType<Guid>()).Distinct().ToList();
        if (ids.Count == 0)
        {
            return [];
        }

        var others = await db.CashExpenses.AsNoTracking()
            .Where(expense => ids.Contains(expense.Id))
            .Select(expense => new { expense.Id, expense.CashBoxId, expense.SiteId, expense.Number })
            .ToListAsync(cancellationToken);
        var sites = await SitesAsync(others.Select(other => other.SiteId), cancellationToken);
        return others.ToDictionary(other => other.Id, other => new CashMovedRef(other.Id, other.CashBoxId, sites[other.SiteId].Code, other.Number));
    }

    public async Task<CashExpenseDetailResponse> ExpenseDetailAsync(CashExpense expense, CancellationToken cancellationToken)
    {
        var response = (await ExpensesAsync([expense], cancellationToken))[0];
        var photos = await db.Photos.AsNoTracking()
            .Where(photo => photo.CashExpenseId == expense.Id)
            .OrderBy(photo => photo.CreatedAt)
            .ThenBy(photo => photo.RowVersion)
            .ToListAsync(cancellationToken);
        var events = await db.CashEvents.AsNoTracking()
            .Where(cashEvent => cashEvent.SubjectType == CashSubjectType.Expense && cashEvent.SubjectId == expense.Id)
            .ToListAsync(cancellationToken);
        var names = await directory.GetNamesAsync(
            photos.Select(photo => photo.CreatedBy).Concat(events.Select(cashEvent => cashEvent.CreatedBy)), cancellationToken);

        return CashExpenseDetailResponse.From(
            response,
            photos.Select(photo => new CashExpensePhotoItem(
                photo.Id, photo.ContentStatus, photo.SizeBytes, photo.TakenAt, photo.CreatedAt, Name(names, photo.CreatedBy))).ToList(),

            // Identifiants croissants : tri C#, l'ordre SQL d'un uniqueidentifier ne suit pas l'ordre de creation.
            events.OrderBy(cashEvent => cashEvent.CreatedAt).ThenBy(cashEvent => cashEvent.Id).Select(cashEvent => new CashHistoryItem(
                cashEvent.Id, cashEvent.Type, Status(cashEvent.FromStatus), Status(cashEvent.ToStatus), cashEvent.ReasonCode, cashEvent.ReasonNote,
                cashEvent.Changes, Name(names, cashEvent.CreatedBy), cashEvent.CreatedAt, cashEvent.ClientCreatedAt, cashEvent.Source)).ToList());
    }

    /// <summary>
    /// Depenses qui ressemblent a une autre depense non annulee, <b>sur n'importe laquelle des caisses du meme titulaire</b> (H-CAI-24).
    /// </summary>
    public async Task<IReadOnlySet<Guid>> DuplicatedExpensesAsync(IReadOnlyCollection<CashExpenseCandidate> expenses, CancellationToken cancellationToken)
    {
        var live = expenses.Where(expense => expense.Status != CashExpenseStatus.Cancelled).ToList();
        if (live.Count == 0)
        {
            return new HashSet<Guid>();
        }

        var boxIds = live.Select(expense => expense.CashBoxId).Distinct().ToList();
        var holders = db.CashBoxes.Where(box => boxIds.Contains(box.Id)).Select(box => box.HolderUserId);
        var holderBoxes = await db.CashBoxes.AsNoTracking()
            .Where(box => holders.Contains(box.HolderUserId))
            .Select(box => new { box.Id, box.HolderUserId })
            .ToDictionaryAsync(box => box.Id, box => box.HolderUserId, cancellationToken);
        var allBoxIds = holderBoxes.Keys.ToList();
        var dates = live.Select(expense => expense.Fingerprint.Date).Distinct().ToList();
        var amounts = live.Select(expense => expense.Fingerprint.Amount).Distinct().ToList();

        var others = await db.CashExpenses.AsNoTracking()
            .Where(expense => allBoxIds.Contains(expense.CashBoxId)
                && dates.Contains(expense.Date)
                && amounts.Contains(expense.Amount)
                && expense.Status != CashExpenseStatus.Cancelled)
            .ToListAsync(cancellationToken);
        var byKey = others.ToLookup(expense => (expense.Date, expense.Amount));

        return live
            .Where(expense => byKey[(expense.Fingerprint.Date, expense.Fingerprint.Amount)].Any(other =>
                other.Id != expense.Id
                && holderBoxes[other.CashBoxId] == holderBoxes[expense.CashBoxId]
                && CashDuplicates.IsPossibleDuplicate(expense.Fingerprint, other.Fingerprint())))
            .Select(expense => expense.Id)
            .ToHashSet();
    }

    public async Task<List<CashSiteRef>> SiteRefsAsync(IEnumerable<Guid> siteIds, CancellationToken cancellationToken)
        => (await SitesAsync(siteIds, cancellationToken)).Values
            .OrderBy(site => site.Code, StringComparer.Ordinal)
            .Select(site => new CashSiteRef(site.Id, site.Code, site.Name, site.NameAr))
            .ToList();

    private async Task<Dictionary<Guid, SiteInfo>> SitesAsync(IEnumerable<Guid> siteIds, CancellationToken cancellationToken)
    {
        var ids = siteIds.Distinct().ToList();
        return await db.Sites.AsNoTracking()
            .Where(site => ids.Contains(site.Id))
            .Select(site => new SiteInfo(site.Id, site.Code, site.Name, site.NameAr))
            .ToDictionaryAsync(site => site.Id, cancellationToken);
    }

    private static string? Name(IReadOnlyDictionary<Guid, string> names, Guid? id) => id is { } key && names.TryGetValue(key, out var name) ? name : null;

    private static CashExpenseStatus? Status(string? value) => Enum.TryParse<CashExpenseStatus>(value, out var status) ? status : null;
}
