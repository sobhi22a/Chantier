using Chantier.Core.Entities.Materials;

namespace Chantier.Core.Materials;

/// <summary>Prix d'une unite d'un produit, en DZD hors taxes (donnee commerciale, ADR 0012).</summary>
public sealed record ProductUnitPrice(MeasureUnit Unit, decimal Price);

/// <summary>
/// Prix fige sur une commande (ADR 0022) : le prix, l'unite qu'il chiffre et la masse du sac au moment de la commande. Changer la fiche produit ne
/// change donc aucun montant deja commande ou livre.
/// </summary>
public sealed record OrderPrice(decimal UnitPrice, MeasureUnit Unit, decimal? BagMassKg)
{
    /// <summary>
    /// Montant d'une quantite : convertie dans l'unite du prix <b>sans arrondi intermediaire</b> (multiplier avant de diviser), puis arrondie au
    /// centime « loin de zero ». <c>null</c> si les deux unites ne se convertissent pas.
    /// </summary>
    public decimal? AmountFor(Quantity quantity)
        => UnitConverter.Factors(quantity.Unit, Unit, BagMassKg) is { } factors
            ? Money.Round(quantity.Value * factors.From * UnitPrice / factors.To)
            : null;
}

public static class ProductPricing
{
    /// <summary>Prix applicable a une unite : le sien, sinon celui d'une unite convertible (sac, kg, T). <c>null</c> : prix manquant.</summary>
    public static OrderPrice? For(Product product, MeasureUnit unit)
    {
        var found = product.UnitPrices.FirstOrDefault(price => price.Unit == unit)
            ?? product.UnitPrices.FirstOrDefault(price => UnitConverter.CanConvert(unit, price.Unit, product.BagMassKg));
        return found is null ? null : new OrderPrice(found.Price, found.Unit, product.BagMassKg);
    }
}
