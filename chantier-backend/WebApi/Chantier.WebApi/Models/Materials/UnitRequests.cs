using System.ComponentModel.DataAnnotations;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;

namespace Chantier.WebApi.Models.Materials;

/// <summary>Noms et symboles d'une unité.</summary>
public sealed class UpdateUnitRequest
{
    /// <summary>Version lue avec l'unité ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Nom en français.</summary>
    /// <example>Mètre carré</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(UnitDefinition.NameMaxLength, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameFr { get; set; }

    /// <summary>Nom en arabe (facultatif).</summary>
    /// <example>متر مربع</example>
    [StringLength(UnitDefinition.NameMaxLength, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameAr { get; set; }

    /// <summary>Symbole affiché à côté d'une quantité.</summary>
    /// <example>m²</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(UnitDefinition.SymbolMaxLength, ErrorMessage = "Trop long (12 caractères au maximum).")]
    public string? SymbolFr { get; set; }

    /// <summary>Symbole en arabe (facultatif).</summary>
    /// <example>م²</example>
    [StringLength(UnitDefinition.SymbolMaxLength, ErrorMessage = "Trop long (12 caractères au maximum).")]
    public string? SymbolAr { get; set; }

    public UpdateUnitDto ToDto() => new(Version!, new UnitInput(NameFr, NameAr, SymbolFr, SymbolAr));
}
