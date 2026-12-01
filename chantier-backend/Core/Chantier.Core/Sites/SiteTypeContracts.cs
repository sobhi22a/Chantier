using Chantier.Core.Entities.Sites;

namespace Chantier.Core.Sites;

public sealed record UpdateSiteTypeDto(string Version, SiteTypeInput Data);

/// <summary>Type d'ouvrage.</summary>
/// <param name="Code">Valeur portée par <c>type</c> sur les chantiers ; ne change jamais.</param>
/// <param name="IsSystem">Type de départ : se renomme et se désactive, ne se supprime pas.</param>
public sealed record SiteTypeResponse(
    Guid Id,
    string Code,
    string NameFr,
    string? NameAr,
    bool IsSystem,
    bool IsActive,
    string Version)
{
    public static SiteTypeResponse From(SiteTypeDefinition type)
        => new(type.Id, type.Code, type.NameFr, type.NameAr, type.IsSystem, type.IsActive, type.Version);
}

public interface ISiteTypeService
{
    /// <summary>Petite liste bornée : sans pagination, triée par nom, « Autre » en dernier.</summary>
    Task<IReadOnlyList<SiteTypeResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default);

    /// <summary><c>TYPE_OUVRAGE_EXISTANT</c> si le nom (sans casse, accents ni espaces superflus) est déjà pris.</summary>
    Task<SiteTypeResponse> CreateAsync(SiteTypeInput input, CancellationToken cancellationToken = default);

    Task<SiteTypeResponse> UpdateAsync(Guid siteTypeId, UpdateSiteTypeDto dto, CancellationToken cancellationToken = default);

    Task<SiteTypeResponse> SetActiveAsync(Guid siteTypeId, bool active, CancellationToken cancellationToken = default);

    /// <summary><c>TYPE_OUVRAGE_UTILISE</c> pour un type de départ ou utilisé par un chantier. Idempotent.</summary>
    Task DeleteAsync(Guid siteTypeId, CancellationToken cancellationToken = default);
}
