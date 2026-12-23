using System.ComponentModel.DataAnnotations;
using Chantier.Core.DTOs.Sites;
using Chantier.Core.Entities.Sites;

namespace Chantier.WebApi.Models.Sites;

/// <summary>Position d'une zone. Ni statut, ni archivage, ni champ d'audit : le client ne les fixe jamais.</summary>
public abstract class ZoneRequestBase
{
    /// <summary>Bloc du chantier (obligatoire).</summary>
    /// <example>Bloc 01</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? Block { get; set; }

    /// <summary>Cote en mètres, 2 décimales, de -20,00 à +60,00 (paramétrable).</summary>
    /// <example>3.4</example>
    public decimal? Elevation { get; set; }

    /// <summary>Type de local (classe, couloir, cantine...).</summary>
    public string? RoomType { get; set; }

    /// <summary>Numéro du local (1 à 999) ; exige un type de local.</summary>
    /// <example>2</example>
    public int? RoomNumber { get; set; }

    /// <summary>Libellé libre, seulement si <c>roomType = Other</c>.</summary>
    /// <example>Façade cantine</example>
    [StringLength(100, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? RoomLabel { get; set; }

    /// <summary>Superficie en m² (facultative), 2 décimales au maximum.</summary>
    /// <example>48.5</example>
    public decimal? Area { get; set; }

    protected ZoneInput ToInput() => new(Block!, Elevation, RoomType, RoomNumber, RoomLabel, Area);
}

/// <summary>Création, y compris hors ligne : <c>clientId</c> rend l'envoi idempotent.</summary>
public sealed class CreateZoneRequest : ZoneRequestBase
{
    /// <summary>Identifiant généré par le téléphone : un renvoi avec le même <c>clientId</c> donne 200 et la même zone.</summary>
    /// <example>7c1e6a52-0d3b-4c59-9a43-6f1f2b9d8e10</example>
    public Guid? ClientId { get; set; }

    /// <summary>Heure du téléphone à la saisie (« saisi le ») : information seulement, jamais utilisée pour trier ou décider.</summary>
    /// <example>2026-11-24T06:58:00Z</example>
    public DateTimeOffset? ClientCreatedAt { get; set; }

    public CreateZoneDto ToDto() => new(ClientId, ClientCreatedAt, ToInput());
}

public sealed class UpdateZoneRequest : ZoneRequestBase
{
    /// <summary>Version lue avec la zone ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    /// <example>48230</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public UpdateZoneDto ToDto() => new(Version!, ToInput());
}

/// <summary>Un niveau d'une structure : plusieurs zones du même type, numérotées à la suite.</summary>
public sealed class ZoneLevelRequest
{
    /// <summary>Type de local de ce niveau (Floor, Apartment, Bedroom, ou un type du catalogue).</summary>
    /// <example>Apartment</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public string? RoomType { get; set; }

    /// <summary>Nombre de zones créées dans chaque zone du niveau précédent (1 à 200).</summary>
    /// <example>4</example>
    [Range(1, 200, ErrorMessage = "Le nombre doit être compris entre 1 et 200.")]
    public int Count { get; set; }

    /// <summary>Numéro de la première zone (1 par défaut).</summary>
    /// <example>1</example>
    public int? StartNumber { get; set; }

    /// <summary>Superficie en m² de chaque zone du niveau (facultative), 2 décimales au maximum.</summary>
    /// <example>85.5</example>
    public decimal? Area { get; set; }

    /// <summary>Cote en mètres de la première zone ; sans elle, les zones reprennent la cote de leur parent.</summary>
    /// <example>0</example>
    public decimal? ElevationStart { get; set; }

    /// <summary>Écart de cote entre deux zones successives (hauteur d'étage), en mètres. Le serveur fait le calcul.</summary>
    /// <example>3</example>
    public decimal? ElevationStep { get; set; }

    /// <summary>
    /// Vrai : ce niveau est créé au même niveau que le précédent, dans les mêmes zones parentes (par exemple un couloir à côté des
    /// chambres d'un appartement). Faux (défaut) : il est créé à l'intérieur de chaque zone du niveau précédent. Interdit sur le premier niveau.
    /// </summary>
    /// <example>false</example>
    public bool? SameLevelAsPrevious { get; set; }

    public ZoneLevelDto ToDto() => new(RoomType, Count, StartNumber, Area, ElevationStart, ElevationStep, SameLevelAsPrevious ?? false);
}

/// <summary>
/// Structure de zones à créer d'un coup : par exemple un bloc de 6 étages, de 4 appartements par étage et de 4 chambres par appartement.
/// Chaque niveau de <c>levels</c> est répété dans chaque zone du niveau précédent, sauf s'il porte <c>sameLevelAsPrevious</c>.
/// </summary>
public sealed class CreateZoneStructureRequest
{
    /// <summary>Identifiant généré par le téléphone : un renvoi avec le même <c>clientId</c> ne recrée rien.</summary>
    public Guid? ClientId { get; set; }

    /// <summary>Zone qui reçoit la structure ; sans elle, le bloc <c>block</c> la reçoit (il est créé s'il n'existe pas).</summary>
    public Guid? ParentId { get; set; }

    /// <summary>Bloc, obligatoire sans <c>parentId</c>.</summary>
    /// <example>Bloc A</example>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? Block { get; set; }

    /// <summary>Niveaux à créer, du plus haut au plus bas (1 à 4 profondeurs ; des niveaux voisins peuvent partager une profondeur).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public List<ZoneLevelRequest>? Levels { get; set; }

    public ZoneStructureDto ToDto() => new(ClientId, ParentId, Block, (Levels ?? []).Select(level => level.ToDto()).ToList());
}

/// <summary>Copie d'une zone avec tout son contenu : un bloc exige le nom de la copie, une sous-zone est copiée à la suite.</summary>
public sealed class DuplicateZoneRequest
{
    /// <summary>Identifiant généré par le téléphone : un renvoi avec le même <c>clientId</c> ne recopie rien.</summary>
    public Guid? ClientId { get; set; }

    /// <summary>Nom de la copie d'un bloc (zone de premier niveau) ; ignoré pour une sous-zone, qui reste dans son bloc.</summary>
    /// <example>Bloc B</example>
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? Block { get; set; }

    /// <summary>Nombre de copies d'une sous-zone, numérotées à la suite (1 par défaut, 50 au plus).</summary>
    /// <example>1</example>
    [Range(1, 50, ErrorMessage = "Le nombre doit être compris entre 1 et 50.")]
    public int? Count { get; set; }

    /// <summary>Cote en mètres de la copie (et de ses sous-zones qui avaient la même cote que l'original).</summary>
    /// <example>12.8</example>
    public decimal? Elevation { get; set; }

    public ZoneDuplicateDto ToDto() => new(ClientId, Block, Count, Elevation);
}
