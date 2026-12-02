using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;

namespace Chantier.Core.DTOs.Cash;

/// <summary>
/// Origine d'une action de caisse : API REST ou synchronisation du telephone. <paramref name="DeviceAt"/> est l'heure de l'appareil :
/// une information conservee dans l'historique, jamais utilisee pour decider.
/// </summary>
public sealed record CashActionContext(CashEventSource Source = CashEventSource.Api, DateTimeOffset? DeviceAt = null)
{
    public static readonly CashActionContext Api = new();

    /// <summary>L'heure de l'appareil portee par la saisie (<c>clientCreatedAt</c>) sert a l'historique quand l'appelant n'en a pas fourni d'autre.</summary>
    public CashActionContext WithDevice(DateTimeOffset? clientCreatedAt)
        => DeviceAt is null && clientCreatedAt is not null ? this with { DeviceAt = clientCreatedAt } : this;
}

/// <summary>Saisie d'une remise d'argent : ni numero, ni statut, ni auteur (poses par le serveur).</summary>
public sealed record CashTransferFields(decimal? Amount, DateOnly? Date, PaymentMode? PaymentMode, string? Reference, string? Note);

public sealed record CreateCashFundingDto(Guid? ClientId, DateTimeOffset? ClientCreatedAt, CashTransferFields Fields);

/// <summary>Saisie d'une restitution (titulaire) ou d'une restitution constatee par la direction.</summary>
public sealed record CreateCashReturnDto(Guid? ClientId, DateTimeOffset? ClientCreatedAt, CashTransferFields Fields);

public sealed record OpenCashBoxDto(
    Guid? ClientId,
    DateTimeOffset? ClientCreatedAt,
    Guid? HolderUserId,
    Guid? SiteId,
    CashTransferFields Funding,
    decimal? LowBalanceThreshold);

public sealed record DisputeCashFundingDto(string? ReasonCode, string? ReasonNote, decimal? ReceivedAmount);

/// <summary>Saisie d'une depense. <paramref name="WithPhoto"/> : une photo va suivre.</summary>
public sealed record CashExpenseFields(
    decimal? Amount,
    DateOnly? Date,
    Guid? CategoryId,
    Guid? TierId,
    string? BeneficiaryName,
    string? Note,
    string? NoProofReasonCode,
    bool WithPhoto);

public sealed record CreateCashExpenseDto(Guid? ClientId, DateTimeOffset? ClientCreatedAt, CashExpenseFields Fields);

/// <summary>Correction : remplacement complet des champs, avec la version lue.</summary>
public sealed record UpdateCashExpenseDto(string? Version, CashExpenseFields Fields);

/// <summary>« Mettre sur une autre caisse » : caisse ouverte du meme titulaire, identifiant de la nouvelle depense, personne remplacante facultative.</summary>
public sealed record MoveCashExpenseDto(Guid? TargetCashBoxId, Guid? NewClientId, Guid? TierId);

public sealed record CancelCashExpenseDto(string? ReasonCode, string? ReasonNote);

/// <summary>Controle d'une depense par la direction : version lue, motif (rejet) et remarque.</summary>
public sealed record CashReviewDto(string? Version, string? ReasonCode, string? ReasonNote);

/// <summary>Une depense du lot a approuver.</summary>
public sealed record CashBatchItemDto(Guid? ExpenseId, string? Version);

/// <summary>Depenses a controler : seules les caisses visibles, jamais celles du controleur lui-meme.</summary>
public sealed record CashControlQuery(
    string? Status = null,
    Guid? HolderUserId = null,
    Guid? SiteId = null,
    Guid? CategoryId = null,
    DateOnly? From = null,
    DateOnly? To = null,
    int Page = 1,
    int PageSize = Paging.PagingRules.DefaultPageSize,
    string? Sort = null);

/// <summary>Avances aux personnes sur un mois (<c>AAAA-MM</c>), toutes caisses visibles ou, pour la paie, toutes les caisses.</summary>
public sealed record CashAdvancesQuery(string? Month, Guid? SiteId = null, Guid? HolderUserId = null, Guid? TierId = null, string? Q = null);

public sealed record CashLedgerQuery(
    int Page = 1,
    int PageSize = Paging.PagingRules.DefaultPageSize,
    string? Month = null,
    DateOnly? From = null,
    DateOnly? To = null,
    CashLedgerKind? Kind = null,
    Guid? CategoryId = null,
    string? Status = null,
    bool? NoProof = null);

public sealed record CashHoldersQuery(
    Guid? SiteId = null,
    bool IncludeClosed = false,
    int Page = 1,
    int PageSize = Paging.PagingRules.DefaultPageSize,
    string? Sort = null);

public sealed record CashDuplicateQuery(
    DateOnly? Date,
    decimal? Amount = null,
    Guid? CategoryId = null,
    Guid? TierId = null,
    string? BeneficiaryName = null,
    Guid? ExcludeExpenseId = null);
