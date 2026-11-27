using Chantier.Core.Entities.Sites;

namespace Chantier.Core.Sites;

public sealed record UpdateRoomTypeDto(string Version, RoomTypeInput Data);

/// <summary>Type de local.</summary>
/// <param name="Code">Valeur portée par <c>roomType</c> sur les zones ; ne change jamais.</param>
/// <param name="IsSystem">Type de départ : se renomme et se désactive, ne se supprime pas.</param>
public sealed record RoomTypeResponse(
    Guid Id,
    string Code,
    string NameFr,
    string? NameAr,
    bool IsSystem,
    bool IsActive,
    string Version)
{
    public static RoomTypeResponse From(RoomTypeDefinition type)
        => new(type.Id, type.Code, type.NameFr, type.NameAr, type.IsSystem, type.IsActive, type.Version);
}

public interface IRoomTypeService
{
    /// <summary>Petite liste bornée : sans pagination, triée par nom, « Autre » en dernier.</summary>
    Task<IReadOnlyList<RoomTypeResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default);

    /// <summary><c>TYPE_LOCAL_EXISTANT</c> si le nom (sans casse, accents ni espaces superflus) est déjà pris.</summary>
    Task<RoomTypeResponse> CreateAsync(RoomTypeInput input, CancellationToken cancellationToken = default);

    Task<RoomTypeResponse> UpdateAsync(Guid roomTypeId, UpdateRoomTypeDto dto, CancellationToken cancellationToken = default);

    Task<RoomTypeResponse> SetActiveAsync(Guid roomTypeId, bool active, CancellationToken cancellationToken = default);

    /// <summary><c>TYPE_LOCAL_UTILISE</c> pour un type de départ ou utilisé par une zone. Idempotent.</summary>
    Task DeleteAsync(Guid roomTypeId, CancellationToken cancellationToken = default);
}
