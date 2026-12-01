namespace Chantier.Core.Materials;

/// <summary>Saisie d'une ligne de modele.</summary>
public sealed record RequestTemplateLineInput(Guid? ProductId, string? FreeProductName, decimal? QuantityValue, MeasureUnit? Unit);

/// <summary>Ligne d'un modele. <c>ProductActive</c> faux : le produit a ete desactive, la ligne ne peut plus etre demandee telle quelle.</summary>
public sealed record RequestTemplateLineResponse(ProductRefResponse Product, Quantity Quantity, bool ProductActive);

public sealed record RequestTemplateResponse(Guid Id, string Name, IReadOnlyList<RequestTemplateLineResponse> Lines);

/// <summary>Modeles de demande (ADR 0021), communs a tous les chantiers.</summary>
public interface IRequestTemplateService
{
    /// <summary>Tous les modeles, par nom.</summary>
    Task<IReadOnlyList<RequestTemplateResponse>> ListAsync(CancellationToken cancellationToken = default);

    /// <summary>Enregistre un modele ; les lignes suivent les regles d'une demande. Nom deja pris : 422 <c>MODELE_EXISTANT</c>.</summary>
    Task<RequestTemplateResponse> CreateAsync(string? name, IReadOnlyList<RequestTemplateLineInput> lines, CancellationToken cancellationToken = default);

    /// <summary>Supprime un modele ; deja supprime : sans effet.</summary>
    Task DeleteAsync(Guid templateId, CancellationToken cancellationToken = default);
}
