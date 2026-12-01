using Chantier.Core.Entities.Common;
using Chantier.Core.Materials;
using Chantier.Core.Payroll;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Payroll;

/// <summary>
/// Prix par defaut d'une unite, en DZD (un seul par unite). Il s'applique dans la paie quand la personne n'a pas son propre
/// prix pour le metier et qu'aucun prix n'a deja ete convenu pour la tache. Les fiches etablies gardent leurs montants.
/// </summary>
public class UnitRate : BasicEntity
{
    // EF Core
    private UnitRate()
    {
    }

    public MeasureUnit Unit { get; private set; }

    public decimal UnitPrice { get; private set; }

    public static UnitRate Create(MeasureUnit? unit, decimal? unitPrice)
    {
        if (unit is null)
        {
            throw new Exceptions.ValidationException("unit", "L'unité est obligatoire.");
        }

        var rate = new UnitRate { Unit = unit.Value };
        rate.SetPrice(unitPrice);
        return rate;
    }

    public void SetPrice(decimal? unitPrice)
    {
        var errors = new ErrorCollector();
        if (unitPrice is not { } price || price <= 0 || !PayrollRules.IsAmount(price))
        {
            errors.Add("unitPrice", "Le prix est supérieur à 0, 2 décimales au plus.");
        }

        errors.ThrowIfAny();
        UnitPrice = unitPrice!.Value;
    }
}
