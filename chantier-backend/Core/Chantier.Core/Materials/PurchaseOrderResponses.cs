using System.Text.Json.Serialization;

namespace Chantier.Core.Materials;

/// <summary>Demande commandee par un bon.</summary>
public sealed record PurchaseOrderLineResponse(Guid RequestId, string RequestNumber);

/// <summary>Bon de commande : numero, fournisseur, date et demandes. Aucun prix : les montants se lisent sur chaque demande, avec <c>Prices.View</c>.</summary>
public sealed record PurchaseOrderResponse(
    Guid Id,
    string Number,
    Guid SupplierId,
    string? SupplierName,
    DateOnly OrderDate,
    IReadOnlyList<PurchaseOrderLineResponse> Lines);

/// <summary>
/// Bon de commande complet (ADR 0021), pour l'imprimer et saisir « Tout livre » : fournisseur, chantier et les demandes dont la commande active est sur ce bon
/// (une commande annulee n'y figure plus). Telephone du fournisseur : <c>SupplierPhone.View</c> ; prix et montants : <c>Prices.View</c>.
/// </summary>
public sealed record PurchaseOrderDetailResponse(
    Guid Id,
    string Number,
    DateOnly OrderDate,
    Guid SupplierId,
    string? SupplierName,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? SupplierPhone,
    Guid SiteId,
    string SiteCode,
    string SiteName,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? SiteNameAr,
    IReadOnlyList<MaterialRequestResponse> Lines)
{
    /// <summary>Total du bon ; absent sans <c>Prices.View</c> (construit uniquement par <see cref="CommercialProjection"/>).</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public PurchaseOrderCommercialResponse? Commercial { get; init; }
}

/// <summary>Resultat d'une commande groupee : <c>Created = false</c> si le meme <c>clientId</c> avait deja cree ce bon.</summary>
public sealed record PurchaseOrderCreationResult(PurchaseOrderResponse Order, bool Created);

/// <summary>Dernier fournisseur chez qui un produit du catalogue a ete commande (fournisseur encore actif, chantiers visibles).</summary>
public sealed record LastSupplierResponse(Guid ProductId, Guid SupplierId);
