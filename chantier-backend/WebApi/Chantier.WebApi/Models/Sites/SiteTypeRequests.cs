using System.ComponentModel.DataAnnotations;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Sites;

namespace Chantier.WebApi.Models.Sites;

/// <summary>Noms d'un type d'ouvrage.</summary>
public abstract class SiteTypeRequestBase
{
    /// <summary>Nom en français.</summary>
    /// <example>Mosquée</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(SiteTypeDefinition.NameMaxLength, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameFr { get; set; }

    /// <summary>Nom en arabe (facultatif).</summary>
    /// <example>مسجد</example>
    [StringLength(SiteTypeDefinition.NameMaxLength, ErrorMessage = "Trop long (50 caractères au maximum).")]
    public string? NameAr { get; set; }

    protected SiteTypeInput ToInput() => new(NameFr, NameAr);
}

/// <summary>Nouveau type d'ouvrage.</summary>
public sealed class CreateSiteTypeRequest : SiteTypeRequestBase
{
    public SiteTypeInput ToDto() => ToInput();
}

/// <summary>Renommer un type d'ouvrage.</summary>
public sealed class UpdateSiteTypeRequest : SiteTypeRequestBase
{
    /// <summary>Version lue avec le type ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    public UpdateSiteTypeDto ToDto() => new(Version!, ToInput());
}
