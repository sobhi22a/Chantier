using Chantier.Core.Entities.Sites;

namespace Chantier.Core.DTOs.Sites;

/// <summary>Position d'une zone : bloc, cote (metres) et local, plus sa superficie (m²) facultative. Aucun champ d'audit ni de statut.</summary>
public sealed record ZoneInput(
    string Block,
    decimal? Elevation,
    string? RoomType,
    int? RoomNumber,
    string? RoomLabel,
    decimal? Area = null);

/// <summary><c>ClientId</c> et <c>ClientCreatedAt</c> : creation hors ligne idempotente (regle 6).</summary>
public sealed record CreateZoneDto(Guid? ClientId, DateTimeOffset? ClientCreatedAt, ZoneInput Data);

public sealed record UpdateZoneDto(string Version, ZoneInput Data);
