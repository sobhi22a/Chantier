using System.ComponentModel.DataAnnotations;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;

namespace Chantier.WebApi.Models.Materials;

/// <summary>Une ligne de modèle : un produit du catalogue ou un nom libre, et sa quantité.</summary>
public sealed class RequestTemplateLineBody
{
    /// <summary>Produit du catalogue (actif). Exactement un de <c>productId</c> et <c>freeProductName</c>.</summary>
    public Guid? ProductId { get; set; }

    /// <summary>« Autre produit » : nom libre de 3 à 100 caractères.</summary>
    [StringLength(100, ErrorMessage = "Trop long (100 caractères au maximum).")]
    public string? FreeProductName { get; set; }

    /// <summary>Quantité avec son unité.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public QuantityBody? Quantity { get; set; }

    public RequestTemplateLineInput ToInput() => new(ProductId, FreeProductName, Quantity?.Value, Quantity?.Unit);
}

/// <summary>Un modèle de demande : un nom et 1 à 30 produits.</summary>
public sealed class CreateRequestTemplateRequest
{
    /// <example>Coulage de dalle</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(RequestTemplate.NameMaxLength, ErrorMessage = "Trop long (80 caractères au maximum).")]
    public string? Name { get; set; }

    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [MaxLength(RequestGroup.MaxLines, ErrorMessage = "30 produits au plus par modèle.")]
    public IReadOnlyList<RequestTemplateLineBody>? Lines { get; set; }
}
