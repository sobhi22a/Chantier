using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;

namespace Chantier.Core.Entities.Materials;

/// <summary>
/// Commande d'une demande validee (une seule commande active par demande) : fournisseur, date, date de livraison prevue, prix. C'est une ligne d'un
/// bon de commande (<see cref="PurchaseOrder"/>, numero BC-nnn) ; les commandes enregistrees avant les bons n'en ont pas (ADR 0018).
/// <b>Prix unitaire, montant et reference externe (<see cref="PurchaseOrderNumber"/>) sont des donnees commerciales</b> : jamais rendus sans <c>Prices.View</c>, jamais synchronises (ADR 0012) ;
/// l'objet <c>commercial</c> n'est construit que par <see cref="CommercialProjection"/>. Quantite et unite sont celles de la demande (non modifiables).
/// Annulee, elle reste en base (historique) et libere la demande ; une nouvelle commande est alors possible.
/// </summary>
public class MaterialOrder : BasicEntity, ISiteScoped
{
    public const int PurchaseOrderNumberMaxLength = 50;

    // EF Core
    private MaterialOrder()
    {
    }

    public Guid SiteId { get; private set; }

    public Guid RequestId { get; private set; }

    public Guid? ClientId { get; private set; }

    public Guid SupplierId { get; private set; }

    public DateOnly OrderDate { get; private set; }

    public DateOnly? ExpectedDeliveryDate { get; private set; }

    /// <summary>
    /// Prix unitaire hors taxes en DZD (commercial) : copie de la fiche produit a la commande, ou saisi pour cette commande. La fiche produit ne le change
    /// jamais ensuite ; seule la modification de la commande le fait (<see cref="ChangePrice"/>).
    /// </summary>
    public decimal? UnitPrice { get; private set; }

    /// <summary>Unite chiffree par <see cref="UnitPrice"/> ; <c>null</c> pour une commande anterieure aux prix produit (prix par unite de la demande).</summary>
    public MeasureUnit? PriceUnit { get; private set; }

    /// <summary>Masse du sac au moment de la commande : les conversions d'un montant ne changent plus.</summary>
    public decimal? PriceBagMassKg { get; private set; }

    /// <summary>Prix fige ; <c>null</c> sans prix ou pour une commande anterieure aux prix produit.</summary>
    public OrderPrice? FrozenPrice => UnitPrice is { } price && PriceUnit is { } unit ? new OrderPrice(price, unit, PriceBagMassKg) : null;

    /// <summary>Montant de la quantite de la demande au prix fige, arrondi au centime (commercial, calcule par le serveur).</summary>
    public decimal? Amount { get; private set; }

    /// <summary>Reference externe saisie par les Achats (comptabilite, bon papier) : facultative, libre. Le numero du bon est <see cref="PurchaseOrder.Number"/>.</summary>
    public string? PurchaseOrderNumber { get; private set; }

    /// <summary>Bon de commande qui porte le numero ; <c>null</c> pour une commande anterieure aux bons.</summary>
    public Guid? PurchaseOrderId { get; private set; }

    public string? Note { get; private set; }

    public DateTimeOffset? CancelledAt { get; private set; }

    public Guid? CancelledBy { get; private set; }

    public string? CancelReasonCode { get; private set; }

    public string? CancelReasonNote { get; private set; }

    public bool IsActive => CancelledAt is null;

    /// <summary>Ligne du bon <paramref name="purchaseOrder"/> : le chantier est celui du bon.</summary>
    public static MaterialOrder Create(
        PurchaseOrder purchaseOrder, Guid requestId, Guid? clientId, ValidatedOrderFields fields, Quantity ordered, OrderPrice price)
    {
        var order = new MaterialOrder
        {
            SiteId = purchaseOrder.SiteId,
            PurchaseOrderId = purchaseOrder.Id,
            RequestId = requestId,
            ClientId = clientId,
            OrderDate = fields.OrderDate,
        };
        order.UnitPrice = price.UnitPrice;
        order.PriceUnit = price.Unit;
        order.PriceBagMassKg = price.BagMassKg;
        order.Amount = price.AmountFor(ordered)
            ?? throw new DomainRuleException(ErrorCodes.PrixProduitManquant, "Le produit n'a pas de prix pour l'unité de cette demande.");
        EnsureStorable(order.Amount);
        order.Assign(fields);
        return order;
    }

    /// <summary>Champs actuels, dans la forme de saisie (la date de commande ne se modifie pas).</summary>
    public OrderFields CurrentFields() => new(SupplierId, OrderDate, ExpectedDeliveryDate, PurchaseOrderNumber, Note);

    /// <summary>
    /// Applique des champs valides et renvoie les deux historiques : modifications <b>non commerciales</b> (fournisseur, date prevue, remarque) et modifications
    /// <b>commerciales</b> (reference externe ; evenement sensible, jamais montre sans <c>Prices.View</c>). Le prix a sa methode : <see cref="ChangePrice"/>.
    /// </summary>
    public (IReadOnlyList<FieldChange> General, IReadOnlyList<FieldChange> Commercial) ApplyEdit(ValidatedOrderFields next)
    {
        var general = new List<FieldChange>();
        var commercial = new List<FieldChange>();

        if (next.SupplierId != SupplierId)
        {
            general.Add(new FieldChange(OrderFieldNames.SupplierId, SupplierId.ToString(), next.SupplierId.ToString()));
        }

        if (next.ExpectedDeliveryDate != ExpectedDeliveryDate)
        {
            general.Add(new FieldChange(OrderFieldNames.ExpectedDeliveryDate, Format(ExpectedDeliveryDate), Format(next.ExpectedDeliveryDate)));
        }

        if (next.Note != Note)
        {
            general.Add(new FieldChange(OrderFieldNames.Note, Note, next.Note));
        }

        if (next.PurchaseOrderNumber != PurchaseOrderNumber)
        {
            commercial.Add(new FieldChange(OrderFieldNames.PurchaseOrderNumber, PurchaseOrderNumber, next.PurchaseOrderNumber));
        }

        Assign(next);
        return (general, commercial);
    }

    /// <summary>
    /// Change le prix de cette commande seulement (la fiche produit ne bouge pas), dans la meme unite, et recalcule son montant.
    /// Renvoie la modification a historiser, ou <c>null</c> si le prix est le meme.
    /// </summary>
    public FieldChange? ChangePrice(decimal unitPrice, Quantity ordered)
    {
        if (unitPrice == UnitPrice)
        {
            return null;
        }

        // Commande anterieure aux prix produit : prix par unite de la demande.
        var amount = FrozenPrice is { } frozen
            ? (frozen with { UnitPrice = unitPrice }).AmountFor(ordered)
            : Money.Amount(ordered.Value, unitPrice);
        EnsureStorable(amount);

        var change = new FieldChange(OrderFieldNames.UnitPrice, PriceText(UnitPrice), PriceText(unitPrice));
        UnitPrice = unitPrice;
        Amount = amount;
        return change;
    }

    /// <summary>Prix tel qu'il est ecrit dans l'historique.</summary>
    public static string? PriceText(decimal? price) => price?.ToString("0.00", System.Globalization.CultureInfo.InvariantCulture);

    private static void EnsureStorable(decimal? amount)
    {
        if (amount > Money.MaxAmount)
        {
            throw new DomainRuleException(ErrorCodes.QuantiteInvalide, "Le montant dépasse la limite : vérifiez la quantité et le prix.");
        }
    }

    public void Cancel(string reasonCode, string? reasonNote, Guid by, DateTimeOffset at)
    {
        CancelledAt = at;
        CancelledBy = by;
        CancelReasonCode = reasonCode;
        CancelReasonNote = reasonNote;
    }

    private static string? Format(DateOnly? date) => date?.ToString("yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture);

    private void Assign(ValidatedOrderFields fields)
    {
        SupplierId = fields.SupplierId;
        ExpectedDeliveryDate = fields.ExpectedDeliveryDate;
        PurchaseOrderNumber = fields.PurchaseOrderNumber;
        Note = fields.Note;
    }
}
