using System.Diagnostics.CodeAnalysis;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;

namespace Chantier.Core.Cash;

/// <summary>
/// Caisse d'un chef sur un chantier. Tous les montants sont en DZD et calcules par le serveur ; le solde peut etre negatif.
/// Le code et le nom du chantier sont portes par la reponse : la direction voit des chantiers ou elle n'est pas affectee.
/// </summary>
public sealed record CashBoxResponse(
    Guid Id,
    Guid? ClientId,
    string Number,
    Guid SiteId,
    string SiteCode,
    string SiteName,
    string? SiteNameAr,
    Guid HolderUserId,
    string HolderName,
    CashBoxStatus Status,
    DateOnly OpenedOn,
    DateTimeOffset? ClosedAt,
    string? ClosedByName,
    decimal? LowBalanceThreshold,
    decimal Balance,
    decimal Available,
    decimal PendingFundingAmount,
    decimal PendingReturnAmount,
    decimal ReceivedAmount,
    decimal ReturnedAmount,
    decimal SpentAmount,
    int ToControlCount,
    decimal ToControlAmount,
    decimal RejectedAmount,
    DateTimeOffset? LastHolderOperationAt,
    IReadOnlyList<CashBoxMark> Marks,
    string Version,
    DateTimeOffset CreatedAt,
    string? CreatedByName);

/// <summary>Contestation d'une remise par celui qui devait la recevoir.</summary>
public sealed record CashDisputeResponse(string ReasonCode, string? Note, decimal? ReceivedAmount, string? ByName, DateTimeOffset At);

/// <summary>Annulation (<c>reasonCode</c> absent pour une remise : le motif est le texte <c>note</c>).</summary>
public sealed record CashCancellationResponse(string? ReasonCode, string? Note, string? ByName, DateTimeOffset At);

/// <summary>Dernier controle d'une depense (complement demande ou rejet).</summary>
public sealed record CashReviewResponse(string? ReasonCode, string? Note, string? ByName, DateTimeOffset At);

public sealed record CashTransferResponse(
    Guid Id,
    Guid? ClientId,
    DateTimeOffset? ClientCreatedAt,
    Guid CashBoxId,
    Guid SiteId,
    string SiteCode,
    CashTransferKind Kind,
    string Number,
    decimal Amount,
    DateOnly Date,
    PaymentMode PaymentMode,
    string? Reference,
    string? Note,
    CashTransferStatus Status,
    bool ObservedByDirection,
    CashDisputeResponse? Dispute,
    DateTimeOffset? ConfirmedAt,
    string? ConfirmedByName,
    CashCancellationResponse? Cancellation,
    IReadOnlyList<CashTransferMark> Marks,
    string Version,
    DateTimeOffset CreatedAt,
    string? CreatedByName);

/// <summary>Reference a l'autre depense d'un changement de caisse.</summary>
public sealed record CashMovedRef(Guid ExpenseId, Guid CashBoxId, string SiteCode, string Number);

/// <summary>Depense telle que renvoyee par l'API. Tous les champs sont toujours ecrits (nuls compris).</summary>
public record CashExpenseResponse
{
    public required Guid Id { get; init; }

    public required Guid? ClientId { get; init; }

    public required DateTimeOffset? ClientCreatedAt { get; init; }

    public required Guid CashBoxId { get; init; }

    public required Guid SiteId { get; init; }

    public required string SiteCode { get; init; }

    public required Guid HolderUserId { get; init; }

    public required string HolderName { get; init; }

    /// <summary>Numero <c>DEC-nnn</c> du chantier, donne par le serveur ; jamais reutilise.</summary>
    public required string Number { get; init; }

    public required decimal Amount { get; init; }

    public required DateOnly Date { get; init; }

    public required Guid CategoryId { get; init; }

    public required string CategoryNameFr { get; init; }

    public required string? CategoryNameAr { get; init; }

    public required Guid? TierId { get; init; }

    /// <summary>Nom de la personne payee (rempli par le serveur, 150 caracteres au plus) ou beneficiaire saisi.</summary>
    public required string? BeneficiaryName { get; init; }

    public required string? Note { get; init; }

    public required string? NoProofReasonCode { get; init; }

    public required CashExpenseStatus Status { get; init; }

    public required CashReviewResponse? Review { get; init; }

    public required string? HolderReply { get; init; }

    public required CashCancellationResponse? Cancellation { get; init; }

    /// <summary>Depense recreee sur une autre caisse par « Mettre sur une autre caisse » (cette depense est alors annulee).</summary>
    public required CashMovedRef? MovedTo { get; init; }

    /// <summary>Depense d'origine, quand celle-ci a ete creee par « Mettre sur une autre caisse ».</summary>
    public required CashMovedRef? MovedFrom { get; init; }

    /// <summary>Photos dont le fichier est recu.</summary>
    public required int PhotoCount { get; init; }

    /// <summary>Photos annoncees dont le fichier n'est pas encore arrive.</summary>
    public required int PendingPhotoCount { get; init; }

    public required IReadOnlyList<CashExpenseMark> Marks { get; init; }

    public required string Version { get; init; }

    public required DateTimeOffset CreatedAt { get; init; }

    public required string? CreatedByName { get; init; }

    public required DateTimeOffset? UpdatedAt { get; init; }

    public required string? UpdatedByName { get; init; }
}

/// <summary>Photo dans le detail d'une depense : le fichier se lit par <c>GET /cash-photos/{id}/content</c>.</summary>
public sealed record CashExpensePhotoItem(
    Guid Id, PhotoContentStatus ContentStatus, long SizeBytes, DateTimeOffset TakenAt, DateTimeOffset CreatedAt, string? CreatedByName);

public sealed record CashHistoryItem(
    Guid Id,
    CashEventType Type,
    CashExpenseStatus? FromStatus,
    CashExpenseStatus? ToStatus,
    string? ReasonCode,
    string? ReasonNote,
    IReadOnlyList<FieldChange>? Changes,
    string? ActorName,
    DateTimeOffset OccurredAt,
    DateTimeOffset? DeviceAt,
    CashEventSource Source);

/// <summary>
/// Depense avec ses photos et son historique. Constructeur <b>prive</b> (fabrique <see cref="From"/>) : un constructeur public a parametres ferait lire au
/// generateur du contrat les seuls parametres comme « obligatoires », et les champs herites deviendraient tous facultatifs pour les clients.
/// </summary>
public sealed record CashExpenseDetailResponse : CashExpenseResponse
{
    [SetsRequiredMembers]
    private CashExpenseDetailResponse(CashExpenseResponse expense, IReadOnlyList<CashExpensePhotoItem> photos, IReadOnlyList<CashHistoryItem> history)
        : base(expense)
    {
        Photos = photos;
        History = history;
    }

    public required IReadOnlyList<CashExpensePhotoItem> Photos { get; init; }

    public required IReadOnlyList<CashHistoryItem> History { get; init; }

    public static CashExpenseDetailResponse From(CashExpenseResponse expense, IReadOnlyList<CashExpensePhotoItem> photos, IReadOnlyList<CashHistoryItem> history)
        => new(expense, photos, history);
}

/// <summary>Ce qui empeche de cloturer une caisse : montant restant et numeros a traiter.</summary>
public sealed record CashClosureBlockers(decimal Balance, IReadOnlyList<string> PendingTransfers, IReadOnlyList<string> ExpensesToControl);

/// <summary>
/// Fiche d'une caisse. <c>pendingTransfers</c> : remises a confirmer ou contestees. <c>closureBlockers</c> : seulement avec le droit de gerer
/// les caisses, sur une caisse ouverte.
/// </summary>
public sealed record CashBoxDetailResponse(
    CashBoxResponse CashBox,
    IReadOnlyList<CashTransferResponse> PendingTransfers,
    IReadOnlyList<CashExpenseResponse> ExpensesToComplete,
    IReadOnlyList<CashExpenseResponse> RecentlyRejected,
    CashClosureBlockers? ClosureBlockers);

public sealed record CashTransferResult(CashTransferResponse Transfer, CashBoxResponse CashBox);

public sealed record CashExpenseResult(CashExpenseDetailResponse Expense, IReadOnlyList<CashBoxResponse> CashBoxes);

/// <summary>Avance donnee a une personne sur un chantier : total compte (saisie, a completer, approuvee) et total rejete.</summary>
public sealed record CashAdvanceSite(Guid SiteId, string SiteCode, decimal Total, decimal RejectedTotal);

public sealed record CashAdvancePerson(Guid TierId, string FullName, decimal Total, decimal RejectedTotal, IReadOnlyList<CashAdvanceSite> Sites);

/// <summary>Avances d'un mois, par personne : <c>total</c> hors depenses annulees et rejetees, <c>rejectedTotal</c> a part.</summary>
public sealed record CashAdvancesResponse(string Month, decimal Total, decimal RejectedTotal, IReadOnlyList<CashAdvancePerson> Items);

/// <summary>Resultat d'une depense du lot : <c>applied</c>, <c>duplicate</c> (deja approuvee) ou <c>rejected</c> avec son code.</summary>
public sealed record CashBatchItemResult(Guid ExpenseId, string Status, string? Code);

public sealed record CashBatchResponse(IReadOnlyList<CashBatchItemResult> Results);

public sealed record CashPhotoResponse(
    Guid Id,
    Guid? ClientId,
    Guid ExpenseId,
    Guid CashBoxId,
    Guid SiteId,
    DateTimeOffset TakenAt,
    string ContentType,
    long SizeBytes,
    PhotoContentStatus ContentStatus,
    string Version,
    DateTimeOffset CreatedAt);

/// <summary>Mes caisses ; <c>totalBalance</c> = somme des soldes des caisses ouvertes (information : on ne depense jamais « sur le total »).</summary>
public sealed record CashMineResponse(IReadOnlyList<CashBoxResponse> Items, decimal TotalBalance);

/// <summary>Montants additionnes de plusieurs caisses (vue par chef et total general).</summary>
public sealed record CashHolderTotals(
    int OpenBoxCount,
    decimal ReceivedAmount,
    decimal ReturnedAmount,
    decimal SpentAmount,
    decimal Balance,
    decimal Available,
    int ToControlCount,
    decimal ToControlAmount,
    decimal RejectedAmount)
{
    public static CashHolderTotals Of(IReadOnlyCollection<CashBox> boxes) => new(
        boxes.Count(box => box.IsOpen),
        boxes.Sum(box => box.ReceivedAmount),
        boxes.Sum(box => box.ReturnedAmount),
        boxes.Sum(box => box.SpentAmount),
        boxes.Sum(box => box.Balance),
        boxes.Sum(box => box.Available),
        boxes.Sum(box => box.ToControlCount),
        boxes.Sum(box => box.ToControlAmount),
        boxes.Sum(box => box.RejectedAmount));
}

/// <summary>Une ligne par chef, ses totaux (soldes negatifs compris) et le detail par caisse.</summary>
public sealed record CashHolderResponse(
    Guid HolderUserId,
    string HolderName,
    int OpenBoxCount,
    decimal ReceivedAmount,
    decimal ReturnedAmount,
    decimal SpentAmount,
    decimal Balance,
    decimal Available,
    int ToControlCount,
    decimal ToControlAmount,
    decimal RejectedAmount,
    IReadOnlyList<CashBoxMark> Marks,
    IReadOnlyList<CashBoxResponse> Boxes);

/// <summary><c>totals</c> porte sur tout le filtre, pas sur la page.</summary>
public sealed record CashHoldersResponse(IReadOnlyList<CashHolderResponse> Items, int Page, int PageSize, int TotalCount, CashHolderTotals Totals);

public sealed record CashPersonRef(Guid UserId, string FullName);

public sealed record CashSiteRef(Guid SiteId, string Code, string Name, string? NameAr);

public sealed record CashFiltersResponse(IReadOnlyList<CashPersonRef> Holders, IReadOnlyList<CashSiteRef> Sites);

/// <summary>Chef a qui une caisse peut etre ouverte, avec ses chantiers sans caisse ouverte.</summary>
public sealed record CashEligibleHolder(Guid UserId, string FullName, IReadOnlyList<CashSiteRef> Sites);

public sealed record CashEligibleHoldersResponse(IReadOnlyList<CashEligibleHolder> Items);

/// <summary>
/// Ligne du journal. <c>effect</c> signe (0 si la ligne ne compte pas) ; <c>balanceAfter</c> calcule sur le journal complet, avant les filtres.
/// <c>status</c> : statut d'un transfert ou d'une depense selon <c>kind</c>.
/// </summary>
public sealed record CashLedgerLine(
    CashLedgerKind Kind,
    Guid Id,
    string Number,
    DateOnly Date,
    Guid? CategoryId,
    string? CategoryNameFr,
    string? CategoryNameAr,
    string? BeneficiaryName,
    decimal Amount,
    decimal Effect,
    decimal BalanceAfter,
    string Status,
    IReadOnlyList<CashExpenseMark> Marks,
    DateTimeOffset CreatedAt);

public sealed record CashCategoryResponse(
    Guid Id,
    string NameFr,
    string? NameAr,
    bool RequiresPerson,
    bool RequiresNote,
    string? SystemCode,
    int SortOrder,
    bool IsActive,
    string Version)
{
    public static CashCategoryResponse From(CashCategory category) => new(
        category.Id, category.NameFr, category.NameAr, category.RequiresPerson, category.RequiresNote,
        category.SystemCode, category.SortOrder, category.IsActive, category.Version);
}

public sealed record CashReasonsResponse(
    IReadOnlyList<string> NoProof,
    IReadOnlyList<string> ExpenseCancellation,
    IReadOnlyList<string> ExpenseRejection,
    IReadOnlyList<string> FundingDispute);

public sealed record CashSettingsResponse(
    bool OpeningEnabled,
    int OldExpenseDays,
    decimal? LargeAmountThreshold,
    int MaxPhotosPerExpense,
    long MaxPhotoBytes,
    int NoteMaxLength,
    int BeneficiaryMaxLength,
    int ReferenceMaxLength,
    CashReasonsResponse Reasons)
{
    public static CashSettingsResponse From(CashOptions options, long maxPhotoBytes) => new(
        options.AllowOpening,
        options.OldExpenseDays,
        options.LargeAmountThreshold,
        options.MaxPhotosPerExpense,
        maxPhotoBytes,
        CashRules.NoteMaxLength,
        CashRules.BeneficiaryMaxLength,
        CashRules.ReferenceMaxLength,
        new CashReasonsResponse(
            options.Reasons.NoProof, options.Reasons.ExpenseCancellation, options.Reasons.ExpenseRejection, options.Reasons.FundingDispute));
}

/// <summary>Depense deja saisie qui ressemble a la saisie en cours.</summary>
public sealed record CashDuplicateItem(Guid ExpenseId, Guid CashBoxId, string SiteCode, string Number, decimal Amount, DateOnly Date);

/// <summary><c>advancesThisMonth</c> : deja donne a la personne ce mois-ci sur mes caisses ; absent sans <c>tierId</c>.</summary>
public sealed record CashDuplicateCheckResponse(IReadOnlyList<CashDuplicateItem> Duplicates, decimal? AdvancesThisMonth);

/// <summary>Resultats d'une creation idempotente : <c>Created = false</c> si le meme <c>clientId</c> avait deja ete recu.</summary>
public sealed record CashBoxCreationResult(CashBoxDetailResponse Detail, bool Created);

public sealed record CashTransferCreationResult(CashTransferResult Result, bool Created);

public sealed record CashExpenseCreationResult(CashExpenseResult Result, bool Created);

public sealed record CashPhotoCreationResult(CashPhotoResponse Photo, bool Created);

/// <summary>Fichier d'un justificatif ouvert en lecture.</summary>
public sealed record CashPhotoContent(Stream Content, string ContentType);
