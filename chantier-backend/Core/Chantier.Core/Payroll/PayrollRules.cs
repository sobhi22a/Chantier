using Chantier.Core.Entities.Payroll;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Payroll;

/// <summary>Regles de calcul de la paie, en DZD (regle 4 : 2 decimales, arrondi « loin de zero »).</summary>
public static class PayrollRules
{
    /// <summary>Jours travailles d'un mois : sert a valoriser un jour d'absence (salaire / 26).</summary>
    public const int WorkingDaysPerMonth = 26;

    /// <summary>Plus grand montant saisi (salaire, prix unitaire, prime, retenue).</summary>
    public const decimal MaxEntry = 999_999_999.99m;

    private const string AmountMessage = "Montant de 0 à 999 999 999,99 DA, 2 décimales au plus.";

    /// <summary>L'arrondi porte sur le total des jours, pas sur le prix d'un jour : 26 jours d'absence = tout le salaire.</summary>
    public static decimal AbsenceAmount(decimal baseSalary, decimal days) => Money.Round(baseSalary * days / WorkingDaysPerMonth);

    /// <summary>
    /// Montant d'une part de tache : ecart entre le cumul apres et le cumul avant, arrondis. Au meme prix, les acomptes
    /// successifs font ainsi exactement le montant de la tache.
    /// </summary>
    public static decimal TaskAmount(decimal quantity, decimal unitPrice, int percentBefore, int percent)
        => Money.Round(quantity * unitPrice * (percentBefore + percent) / 100m)
            - Money.Round(quantity * unitPrice * percentBefore / 100m);

    public static decimal Net(decimal baseSalary, decimal absence, decimal tasks, decimal bonus, decimal deduction)
    {
        var net = baseSalary - absence + tasks + bonus - deduction;
        return net >= 0
            ? net
            : throw new DomainRuleException(ErrorCodes.MontantInvalide, "Les retenues dépassent ce qui est dû : le net serait négatif.");
    }

    public static bool IsAmount(decimal amount) => amount is >= 0 and <= MaxEntry && decimal.Round(amount, Money.Decimals) == amount;

    public static void CheckEntry(PayMode mode, decimal absenceDays, decimal bonus, decimal deduction, string? note)
    {
        var errors = new ErrorCollector();
        if (absenceDays is < 0 or > WorkingDaysPerMonth || decimal.Round(absenceDays, 1) != absenceDays)
        {
            errors.Add("absenceDays", $"De 0 à {WorkingDaysPerMonth} jours, une décimale au plus.");
        }
        else if (mode == PayMode.PerTask && absenceDays != 0)
        {
            errors.Add("absenceDays", "Les absences ne concernent qu'un salaire au mois.");
        }

        if (!IsAmount(bonus))
        {
            errors.Add("bonus", AmountMessage);
        }

        if (!IsAmount(deduction))
        {
            errors.Add("deduction", AmountMessage);
        }

        if (note?.Trim().Length > Payslip.NoteMaxLength)
        {
            errors.Add("note", $"Trop long ({Payslip.NoteMaxLength} caractères au maximum).");
        }

        errors.ThrowIfAny();
    }
}
