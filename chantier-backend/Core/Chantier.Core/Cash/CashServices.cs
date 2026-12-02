using Chantier.Core.DTOs.Cash;
using Chantier.Core.DTOs.Materials;
using Chantier.Core.Paging;

namespace Chantier.Core.Cash;

// Toutes les ecritures ci-dessous : tout ou rien (ligne, numero, historique, totaux dans une seule transaction, sous le verrou de la caisse),
// droits verifies par l'acces a la caisse (jamais par la seule affectation au chantier). Elles servent l'API REST et, au lot 2, la synchronisation.

/// <summary>Ouverture et reglages d'une caisse (direction).</summary>
public interface ICashBoxService
{
    /// <summary>Ouvre une caisse avec sa premiere alimentation (a confirmer). Un meme <c>clientId</c> renvoie la meme caisse.</summary>
    Task<CashBoxCreationResult> OpenAsync(OpenCashBoxDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashBoxResponse> SetThresholdAsync(Guid boxId, string? version, decimal? lowBalanceThreshold, CashActionContext? context = null, CancellationToken cancellationToken = default);

    /// <summary>
    /// Cloture : solde nul, aucune remise a confirmer ou contestee, aucune depense a controler (<c>CLOTURE_IMPOSSIBLE</c> avec le detail sinon).
    /// Deja cloturee : sans effet.
    /// </summary>
    Task<CashBoxResponse> CloseAsync(Guid boxId, CashActionContext? context = null, CancellationToken cancellationToken = default);
}

/// <summary>Restitutions du chef a la direction (US-CAI-010) : la direction confirme ; jamais l'auteur lui-meme.</summary>
public interface ICashReturnService
{
    /// <summary>Le titulaire rend de l'argent : a confirmer, jamais plus que le disponible de cette caisse.</summary>
    Task<CashTransferCreationResult> AddAsync(Guid boxId, CreateCashReturnDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    /// <summary>La direction constate une restitution (chef absent) : creee confirmee, remarque obligatoire.</summary>
    Task<CashTransferCreationResult> AddObservedAsync(Guid boxId, CreateCashReturnDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashTransferResult> ConfirmAsync(Guid boxId, Guid transferId, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashTransferResult> DisputeAsync(Guid boxId, Guid transferId, string? reasonNote, CashActionContext? context = null, CancellationToken cancellationToken = default);

    /// <summary>Annulation par le titulaire (a confirmer ou contestee) ou par la direction (contestee seulement).</summary>
    Task<CashTransferResult> CancelAsync(Guid boxId, Guid transferId, string? reasonNote, CashActionContext? context = null, CancellationToken cancellationToken = default);
}

/// <summary>Alimentations : saisie par la direction, confirmation ou contestation par le titulaire.</summary>
public interface ICashFundingService
{
    Task<CashTransferCreationResult> AddAsync(Guid boxId, CreateCashFundingDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashTransferResult> ConfirmAsync(Guid boxId, Guid transferId, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashTransferResult> DisputeAsync(Guid boxId, Guid transferId, DisputeCashFundingDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashTransferResult> CancelAsync(Guid boxId, Guid transferId, string? reasonNote, CashActionContext? context = null, CancellationToken cancellationToken = default);
}

/// <summary>Depenses du titulaire.</summary>
public interface ICashExpenseService
{
    Task<CashExpenseDetailResponse> GetAsync(Guid boxId, Guid expenseId, CancellationToken cancellationToken = default);

    Task<CashExpenseCreationResult> CreateAsync(Guid boxId, CreateCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashExpenseResult> UpdateAsync(Guid boxId, Guid expenseId, UpdateCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashExpenseResult> CancelAsync(Guid boxId, Guid expenseId, CancelCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    /// <summary>
    /// « Mettre sur une autre caisse » (erreur de caisse) : l'originale est annulee (motif « mauvaise caisse »), une nouvelle depense naît sur l'autre caisse
    /// ouverte du meme titulaire avec ses photos, le tout en une transaction. <c>expense</c> = la nouvelle, <c>cashBoxes</c> = les deux caisses.
    /// </summary>
    Task<CashExpenseCreationResult> MoveAsync(Guid boxId, Guid expenseId, MoveCashExpenseDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    /// <summary>« Renvoyer » : le chef repond a une demande de complement (A completer -&gt; Saisie).</summary>
    Task<CashExpenseResult> ResubmitAsync(Guid boxId, Guid expenseId, string? reply, CashActionContext? context = null, CancellationToken cancellationToken = default);
}

/// <summary>Controle des depenses par la direction (US-CAI-009) : jamais sur sa propre caisse, une transaction par depense.</summary>
public interface ICashControlService
{
    Task<PagedResult<CashExpenseResponse>> ListAsync(CashControlQuery query, CancellationToken cancellationToken = default);

    Task<CashExpenseResult> ApproveAsync(Guid boxId, Guid expenseId, string? version, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashExpenseResult> RequestInfoAsync(Guid boxId, Guid expenseId, CashReviewDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashExpenseResult> RejectAsync(Guid boxId, Guid expenseId, CashReviewDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashExpenseResult> UndoReviewAsync(Guid boxId, Guid expenseId, CashReviewDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    /// <summary>1 a 50 depenses ; chacune dans sa transaction, un refus n'empeche pas les autres.</summary>
    Task<CashBatchResponse> ApproveBatchAsync(IReadOnlyList<CashBatchItemDto> items, CashActionContext? context = null, CancellationToken cancellationToken = default);
}

/// <summary>Photos de justificatif (ADR 0025) : metadonnees puis fichier JPEG ; lecture reservee a qui voit la caisse.</summary>
public interface ICashPhotoService
{
    Task<CashPhotoCreationResult> CreateAsync(Guid boxId, Guid expenseId, CreatePhotoDto dto, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashPhotoResponse> UploadAsync(Guid photoId, Stream content, string? contentType, long? declaredLength, CashActionContext? context = null, CancellationToken cancellationToken = default);

    Task<CashPhotoContent> OpenAsync(Guid photoId, CancellationToken cancellationToken = default);

    Task RemoveAsync(Guid boxId, Guid expenseId, Guid photoId, CashActionContext? context = null, CancellationToken cancellationToken = default);
}

/// <summary>Lectures de la caisse, limitees aux caisses visibles par l'utilisateur.</summary>
public interface ICashQueryService
{
    Task<CashMineResponse> MineAsync(bool includeClosed, CancellationToken cancellationToken = default);

    Task<CashBoxDetailResponse> DetailAsync(Guid boxId, CancellationToken cancellationToken = default);

    Task<PagedResult<CashLedgerLine>> LedgerAsync(Guid boxId, CashLedgerQuery query, CancellationToken cancellationToken = default);

    Task<CashHoldersResponse> HoldersAsync(CashHoldersQuery query, CancellationToken cancellationToken = default);

    Task<CashFiltersResponse> FiltersAsync(CancellationToken cancellationToken = default);

    Task<CashEligibleHoldersResponse> EligibleHoldersAsync(CancellationToken cancellationToken = default);

    Task<ItemsResponse<CashCategoryResponse>> CategoriesAsync(bool includeInactive, CancellationToken cancellationToken = default);

    Task<CashDuplicateCheckResponse> CheckAsync(CashDuplicateQuery query, CancellationToken cancellationToken = default);
}

/// <summary>Avances aux ouvriers et sous-traitants payees par les caisses (US-CAI-005), pour la retenue saisie a la main sur la paie.</summary>
public interface ICashAdvanceService
{
    /// <summary>Mes caisses (titulaire) ou toutes les caisses visibles (<c>CashBoxes.ViewAll</c>) ; sinon 403.</summary>
    Task<CashAdvancesResponse> ForCashAsync(CashAdvancesQuery query, CancellationToken cancellationToken = default);

    /// <summary>Toutes les caisses, pour la paie (<c>Payroll.View</c>).</summary>
    Task<CashAdvancesResponse> ForPayrollAsync(CashAdvancesQuery query, CancellationToken cancellationToken = default);
}
