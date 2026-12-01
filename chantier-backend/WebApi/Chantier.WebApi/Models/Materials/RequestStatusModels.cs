using System.ComponentModel.DataAnnotations;
using Chantier.Core.Entities.Materials;

namespace Chantier.WebApi.Models.Materials;

/// <summary>Libellé et couleur d'un statut système ; une valeur vide revient à l'origine.</summary>
public sealed class RequestStatusSettingRequest
{
    /// <example>Chez le fournisseur</example>
    [StringLength(30, ErrorMessage = "Trop long (30 caractères au maximum).")]
    public string? LabelFr { get; set; }

    [StringLength(30, ErrorMessage = "Trop long (30 caractères au maximum).")]
    public string? LabelAr { get; set; }

    /// <summary><c>gray blue cyan teal green yellow orange red grape violet</c>.</summary>
    /// <example>cyan</example>
    public string? Color { get; set; }
}

/// <summary>Un sous-statut : nom français obligatoire, nom arabe, couleur et ordre.</summary>
public class SubStatusBody
{
    /// <example>Devis demandé</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameFr { get; set; }

    [StringLength(50, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameAr { get; set; }

    /// <summary><c>gray blue cyan teal green yellow orange red grape violet</c>.</summary>
    /// <example>yellow</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public string? Color { get; set; }

    /// <summary>Ordre d'affichage (0 à 999).</summary>
    public int? SortOrder { get; set; }

    public SubStatusInput ToInput() => new(NameFr, NameAr, Color, SortOrder);
}

public sealed class CreateSubStatusRequest : SubStatusBody
{
    /// <summary>Statut système auquel le sous-statut se rattache.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public RequestStatus? ParentStatus { get; set; }
}

public sealed class UpdateSubStatusRequest : SubStatusBody
{
    /// <summary>Version lue avec le sous-statut.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }
}

/// <summary>Sous-statut à poser sur une ligne ; <c>null</c> le retire.</summary>
public sealed class SetSubStatusBody
{
    public Guid? SubStatusId { get; set; }
}
