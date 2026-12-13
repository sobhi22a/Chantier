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

/// <summary>
/// Un niveau d'une structure : <see cref="Count"/> zones du meme type, numerotees a partir de <see cref="StartNumber"/>.
/// La cote de la zone <c>i</c> vaut <see cref="ElevationStart"/> + <c>i</c> x <see cref="ElevationStep"/> (calcul du serveur) ;
/// sans cote propre, une zone reprend celle de son parent.
/// <see cref="SameLevelAsPrevious"/> : le niveau est cree dans les memes parents que le niveau precedent (3 chambres, 1 couloir,
/// 1 douche, 1 toilette dans chaque appartement) au lieu d'etre place dedans.
/// </summary>
public sealed record ZoneLevelDto(
    string? RoomType,
    int Count,
    int? StartNumber,
    decimal? Area,
    decimal? ElevationStart,
    decimal? ElevationStep,
    bool SameLevelAsPrevious = false);

/// <summary>
/// Structure a creer d'un coup sous <see cref="ParentId"/> (ou, sans parent, sous le bloc <see cref="Block"/>) : chaque niveau de
/// <see cref="Levels"/> est repete dans chaque zone du niveau precedent. <c>ClientId</c> rend l'envoi idempotent.
/// </summary>
public sealed record ZoneStructureDto(Guid? ClientId, Guid? ParentId, string? Block, IReadOnlyList<ZoneLevelDto> Levels);

/// <summary>
/// Copie d'une zone et de tout ce qu'elle contient. Une zone de premier niveau (bloc) exige le nom <see cref="Block"/> de la copie ;
/// une sous-zone est copiee a cote de l'originale, numerotee a la suite (<see cref="Count"/> copies, 1 par defaut).
/// <see cref="Elevation"/> remplace la cote de la zone copiee et de ses sous-zones qui avaient la meme. <c>ClientId</c> rend l'envoi idempotent.
/// </summary>
public sealed record ZoneDuplicateDto(Guid? ClientId, string? Block, int? Count, decimal? Elevation);
