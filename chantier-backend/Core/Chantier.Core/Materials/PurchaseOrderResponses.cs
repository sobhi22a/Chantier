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

/// <summary>Resultat d'une commande groupee : <c>Created = false</c> si le meme <c>clientId</c> avait deja cree ce bon.</summary>
public sealed record PurchaseOrderCreationResult(PurchaseOrderResponse Order, bool Created);

/// <summary>Dernier fournisseur chez qui un produit du catalogue a ete commande (fournisseur encore actif, chantiers visibles).</summary>
public sealed record LastSupplierResponse(Guid ProductId, Guid SupplierId);
