using System.ComponentModel.DataAnnotations;
using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;

namespace Chantier.WebApi.Models.Cash;

/// <summary>Saisie d'une catégorie de dépense.</summary>
public abstract class CashCategoryRequestBase
{
    /// <summary>Nom en français.</summary>
    /// <example>Carburant</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(CashCategory.NameMaxLength, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? NameFr { get; set; }

    /// <summary>Nom en arabe (facultatif).</summary>
    /// <example>وقود</example>
    [StringLength(CashCategory.NameMaxLength, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? NameAr { get; set; }

    /// <summary>La personne payée se choisit dans la liste des personnes du chantier.</summary>
    public bool RequiresPerson { get; set; }

    /// <summary>Une remarque est obligatoire.</summary>
    public bool RequiresNote { get; set; }

    /// <summary>Rang d'affichage ; absent : à la suite des autres (création) ou inchangé (modification).</summary>
    [Range(0, 100_000, ErrorMessage = "La valeur est invalide.")]
    public int? SortOrder { get; set; }

    protected CashCategoryInput ToInput() => new(NameFr, NameAr, RequiresPerson, RequiresNote, SortOrder);
}

/// <summary>Nouvelle catégorie de dépense.</summary>
public sealed class CreateCashCategoryRequest : CashCategoryRequestBase
{
    public CashCategoryInput ToDto() => ToInput();
}

/// <summary>Modifier une catégorie de dépense.</summary>
public sealed class UpdateCashCategoryRequest : CashCategoryRequestBase
{
    /// <summary>Version lue avec la catégorie ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public UpdateCashCategoryDto ToDto() => new(Version!, ToInput());
}
