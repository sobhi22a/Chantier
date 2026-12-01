using Chantier.Core.Entities.Common;
using Chantier.Core.Materials;

namespace Chantier.Core.Entities.Payroll;

/// <summary>Facon de payer une personne : un salaire au mois, ou ses taches terminees (quantite x prix unitaire).</summary>
public enum PayMode
{
    Monthly,
    PerTask,
}

/// <summary>Un prix unitaire : pour un metier et une unite (DZD).</summary>
public sealed record PayRate(Guid TradeId, MeasureUnit Unit, decimal UnitPrice);

/// <summary>
/// Reglage de paie d'une personne (une ligne par personne). Donnee sensible : jamais dans la fiche de la personne ni dans les logs.
/// Les fiches de paie deja etablies gardent leurs montants quand ce reglage change.
/// </summary>
public class TierPay : BasicEntity
{
    // EF Core
    private TierPay()
    {
    }

    public Guid TierId { get; private set; }

    public PayMode Mode { get; private set; }

    /// <summary>Salaire mensuel (paiement au mois seulement).</summary>
    public decimal? MonthlySalary { get; private set; }

    /// <summary>Paiement a la tache : les taches terminees avant cette date ne sont pas payees ici.</summary>
    public DateOnly? TaskPayFrom { get; private set; }

    public List<TierRate> Rates { get; private set; } = [];

    public static TierPay Create(Guid tierId) => new() { TierId = tierId };

    /// <summary>Valeurs deja controlees par <c>PayrollRules</c>.</summary>
    public void Set(PayMode mode, decimal? monthlySalary, DateOnly? taskPayFrom, IReadOnlyCollection<PayRate> rates)
    {
        Mode = mode;
        MonthlySalary = mode == PayMode.Monthly ? monthlySalary : null;
        TaskPayFrom = mode == PayMode.PerTask ? taskPayFrom : null;

        var wanted = mode == PayMode.PerTask ? rates : [];
        Rates.RemoveAll(rate => !wanted.Any(candidate => candidate.TradeId == rate.TradeId && candidate.Unit == rate.Unit));
        foreach (var rate in wanted)
        {
            var existing = Rates.Find(candidate => candidate.TradeId == rate.TradeId && candidate.Unit == rate.Unit);
            if (existing is null)
            {
                Rates.Add(new TierRate(Id, rate.TradeId, rate.Unit, rate.UnitPrice));
            }
            else
            {
                existing.SetPrice(rate.UnitPrice);
            }
        }
    }

    public decimal? PriceOf(Guid tradeId, MeasureUnit unit)
        => Rates.Find(rate => rate.TradeId == tradeId && rate.Unit == unit)?.UnitPrice;
}

public class TierRate
{
    // EF Core
    private TierRate()
    {
    }

    public TierRate(Guid tierPayId, Guid tradeId, MeasureUnit unit, decimal unitPrice)
    {
        Id = Guid.CreateVersion7();
        TierPayId = tierPayId;
        TradeId = tradeId;
        Unit = unit;
        UnitPrice = unitPrice;
    }

    public Guid Id { get; private set; }

    public Guid TierPayId { get; private set; }

    public Guid TradeId { get; private set; }

    public MeasureUnit Unit { get; private set; }

    public decimal UnitPrice { get; private set; }

    public void SetPrice(decimal unitPrice) => UnitPrice = unitPrice;
}
