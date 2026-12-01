using System.Text.Json.Serialization;
using Chantier.Core.Entities.Materials;

namespace Chantier.Core.Materials;

/// <summary>
/// Donnees commerciales d'une commande : prix unitaire HT fige (par <c>priceUnit</c>), montant (quantite x prix, arrondi au centime), valeur recue (somme des montants
/// arrondis des livraisons) et n° de bon de commande, en DZD. <b>Absent sans <c>Prices.View</c></b> et de toute synchronisation (ADR 0012).
/// </summary>
public sealed record OrderCommercialResponse(
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] decimal? UnitPrice,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] decimal? Amount,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] decimal? ReceivedValue,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? PurchaseOrderNumber)
{
    /// <summary>Unité chiffrée par <c>unitPrice</c> ; absente d'une commande antérieure aux prix produit (prix par unité de la demande).</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public MeasureUnit? PriceUnit { get; init; }
}

/// <summary>
/// Commande active d'une demande (une seule), ligne d'un bon de commande : fournisseur, date de commande, livraison prevue. Une commande annulee n'apparait plus ici
/// (elle reste dans l'historique de la demande). Quantite et unite sont celles de la demande.
/// </summary>
/// <param name="PlannedAfterNeedDays">Jours entre la date de besoin et la livraison prevue quand elle la depasse (avertissement, jamais un blocage) ; 0 sinon.</param>
/// <param name="Note">
/// Remarque libre de la commande (200 caracteres), visible de tous les roles qui voient la demande, ChefChantier et ChefEquipe compris, et copiee sur leur telephone :
/// ne jamais y saisir de prix, de remise ni de condition commerciale (le prix a son champ reserve a <c>Prices.View</c>). Aucun controle automatique ne peut le garantir sur un texte libre.
/// </param>
/// <param name="Version">Jeton de concurrence de la commande (entier decimal en chaine).</param>
public sealed record OrderResponse(
    Guid Id,
    Guid SupplierId,
    string? SupplierName,
    DateOnly OrderDate,
    DateOnly? ExpectedDeliveryDate,
    int PlannedAfterNeedDays,
    string? Note,
    string Version)
{
    /// <summary>Numero <c>BC-nnn</c> du bon qui porte cette commande ; absent d'une commande anterieure aux bons. Non commercial : visible de qui voit la demande.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Number { get; init; }

    /// <summary>Identifiant de ce bon, pour le lire en entier ; absent d'une commande anterieure aux bons.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Guid? PurchaseOrderId { get; init; }

    /// <summary>Prix, montant, valeur recue et n° de bon de commande ; absent sans <c>Prices.View</c> (construit uniquement par <see cref="CommercialProjection"/>).</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public OrderCommercialResponse? Commercial { get; init; }
}

/// <summary>Total d'un bon de commande en DZD : somme des montants des lignes. Les lignes sans prix sont comptees a part, jamais devinees.</summary>
public sealed record PurchaseOrderCommercialResponse(decimal Total, int UnpricedLineCount);

/// <summary>Prix qu'une demande prendrait si elle était commandée maintenant.</summary>
/// <param name="UnitPrice">Prix appliqué : celui saisi, sinon celui de la fiche.</param>
/// <param name="ProductUnitPrice">Prix de la fiche produit, dans la même unité.</param>
public sealed record OrderPreviewLineCommercialResponse(decimal UnitPrice, MeasureUnit PriceUnit, decimal Amount, decimal ProductUnitPrice);

/// <summary>Une demande de l'aperçu d'une commande.</summary>
/// <param name="ProductId">Produit du catalogue ; absent d'une demande au nom libre.</param>
public sealed record OrderPreviewLineResponse(Guid RequestId, [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] Guid? ProductId)
{
    /// <summary>Code qui empêche de commander (<c>PRIX_PRODUIT_MANQUANT</c>, <c>PRODUIT_HORS_CATALOGUE</c>...) ; absent si la ligne est commandable.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Blocker { get; init; }

    /// <summary>Prix et montant ; absent sans <c>Prices.View</c> ou sans prix.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public OrderPreviewLineCommercialResponse? Commercial { get; init; }
}

/// <summary>Aperçu d'une commande avant enregistrement : rien n'est écrit, aucun numéro n'est pris. Les montants sont ceux que la commande prendra.</summary>
public sealed record OrderPreviewResponse(IReadOnlyList<OrderPreviewLineResponse> Lines)
{
    /// <summary>Total des lignes chiffrées ; absent sans <c>Prices.View</c>.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public PurchaseOrderCommercialResponse? Commercial { get; init; }
}

/// <summary>Livraison d'une demande, resumee dans son detail : toutes, annulees comprises (une livraison annulee reste visible, barree).</summary>
/// <param name="QuantityInRequestUnit">Quantite convertie dans l'unite de la demande ; absente d'une livraison annulee.</param>
public sealed record RequestDeliveryItem(
    Guid Id,
    string Number,
    DateOnly DeliveryDate,
    Quantity Quantity,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] Quantity? QuantityInRequestUnit,
    DeliveryStatus Status,
    string? DeliveryNoteNumber,
    Conformity Conformity,
    int PhotoCount);

/// <summary>Montant d'une livraison, arrondi au centime (DZD). Absent sans <c>Prices.View</c>.</summary>
/// <param name="Amount">Quantité livrée × prix propre, sinon quantité convertie × prix de la commande.</param>
public sealed record DeliveryCommercialResponse(decimal Amount)
{
    /// <summary>Prix propre d'une unité de la livraison ; absent : celui de la commande s'applique.</summary>
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public decimal? UnitPrice { get; init; }
}

/// <summary>
/// <b>Seul endroit qui construit les objets <c>commercial</c></b> (prix, montants, n° de bon de commande) : ils sont omis sans <c>Prices.View</c> ;
/// la synchronisation ne les construit jamais (ADR 0012).
/// </summary>
public static class CommercialProjection
{
    public static OrderCommercialResponse? ForOrder(MaterialOrder order, decimal receivedValue, bool canViewPrices)
        => canViewPrices
            ? new OrderCommercialResponse(
                order.UnitPrice, order.Amount, order.UnitPrice is null && receivedValue == 0 ? null : receivedValue, order.PurchaseOrderNumber)
            {
                PriceUnit = order.PriceUnit,
            }
            : null;

    public static OrderPreviewLineCommercialResponse? ForPreviewLine(OrderPrice? price, decimal? productUnitPrice, decimal? amount, bool canViewPrices)
        => canViewPrices && price is not null && productUnitPrice is { } sheet && amount is { } computed
            ? new OrderPreviewLineCommercialResponse(
                DecimalScale.Normalize(price.UnitPrice), price.Unit, computed, DecimalScale.Normalize(sheet))
            : null;

    public static DeliveryCommercialResponse? ForDelivery(Delivery delivery, bool canViewPrices)
        => canViewPrices && delivery.Amount is { } amount
            ? new DeliveryCommercialResponse(amount) { UnitPrice = delivery.UnitPrice is { } price ? DecimalScale.Normalize(price) : null }
            : null;

    public static PurchaseOrderCommercialResponse? ForPurchaseOrder(IReadOnlyCollection<decimal?> lineAmounts, bool canViewPrices)
        => canViewPrices
            ? new PurchaseOrderCommercialResponse(lineAmounts.Sum(amount => amount ?? 0m), lineAmounts.Count(amount => amount is null))
            : null;

    public static FollowUpCommercialResponse? ForFollowUp(decimal orderedAmount, decimal receivedValue, bool canViewPrices)
        => canViewPrices ? new FollowUpCommercialResponse(orderedAmount, receivedValue) : null;
}
