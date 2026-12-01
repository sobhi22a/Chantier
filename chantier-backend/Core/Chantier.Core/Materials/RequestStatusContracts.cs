using System.Text.Json.Serialization;
using Chantier.Core.Entities.Materials;

namespace Chantier.Core.Materials;

/// <summary>Sous-statut recopie dans la ligne d'une demande : de quoi l'afficher hors ligne.</summary>
public sealed record RequestSubStatusRef(
    Guid Id,
    string NameFr,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? NameAr,
    string Color);

/// <summary>Libelle et couleur d'un statut systeme ; une valeur absente = valeur d'origine de l'application.</summary>
public sealed record RequestStatusSettingResponse(
    RequestStatus Status,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? LabelFr,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? LabelAr,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Color)
{
    public static RequestStatusSettingResponse From(RequestStatusSetting setting) => new(setting.Status, setting.LabelFr, setting.LabelAr, setting.Color);
}

public sealed record RequestSubStatusResponse(
    Guid Id,
    RequestStatus ParentStatus,
    string NameFr,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? NameAr,
    string Color,
    int SortOrder,
    bool IsActive,
    string Version)
{
    public static RequestSubStatusResponse From(RequestSubStatus subStatus) => new(
        subStatus.Id, subStatus.ParentStatus, subStatus.NameFr, subStatus.NameAr, subStatus.Color, subStatus.SortOrder, subStatus.IsActive, subStatus.Version);
}

/// <summary>Les statuts systeme personnalises (seuls ceux qui le sont) et les sous-statuts.</summary>
public sealed record RequestStatusCatalogResponse(
    IReadOnlyList<RequestStatusSettingResponse> Statuses,
    IReadOnlyList<RequestSubStatusResponse> SubStatuses);

/// <summary>
/// Statuts des demandes (ADR 0020). La lecture est ouverte a qui voit les demandes ; l'ecriture a l'administrateur.
/// </summary>
public interface IRequestStatusService
{
    Task<RequestStatusCatalogResponse> GetAsync(bool includeInactive, CancellationToken cancellationToken = default);

    /// <summary>Statuts systeme personnalises, pour les reglages lus par le mobile.</summary>
    Task<IReadOnlyList<RequestStatusSettingResponse>> CustomisedAsync(CancellationToken cancellationToken = default);

    Task<RequestStatusSettingResponse> SaveSettingAsync(RequestStatus status, string? labelFr, string? labelAr, string? color, CancellationToken cancellationToken = default);

    Task<RequestSubStatusResponse> CreateAsync(RequestStatus parent, SubStatusInput input, CancellationToken cancellationToken = default);

    Task<RequestSubStatusResponse> UpdateAsync(Guid subStatusId, string version, SubStatusInput input, CancellationToken cancellationToken = default);

    Task<RequestSubStatusResponse> SetActiveAsync(Guid subStatusId, bool active, CancellationToken cancellationToken = default);

    /// <summary><c>SOUS_STATUT_UTILISE</c> si une demande le porte (l'historique garde son nom). Idempotent.</summary>
    Task DeleteAsync(Guid subStatusId, CancellationToken cancellationToken = default);
}
