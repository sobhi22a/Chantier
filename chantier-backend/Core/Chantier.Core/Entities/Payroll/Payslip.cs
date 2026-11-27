using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Payroll;

namespace Chantier.Core.Entities.Payroll;

/// <summary>Une part de tache a payer.</summary>
/// <param name="TaskId">Tache.</param>
/// <param name="Quantity">Quantite totale de la tache.</param>
/// <param name="Unit">Unite.</param>
/// <param name="UnitPrice">Prix d'une unite.</param>
/// <param name="Progress">Avancement de la tache a ce moment, en %.</param>
/// <param name="Percent">Part du salaire de la tache payee par cette fiche, en %.</param>
/// <param name="PercentBefore">Part deja portee par d'autres fiches, en %.</param>
public sealed record PayslipTask(
    Guid TaskId, decimal Quantity, MeasureUnit Unit, decimal UnitPrice, int Progress, int Percent, int PercentBefore);

/// <summary>
/// Fiche de paie d'une personne pour un mois (une seule par mois). Net = salaire - retenue d'absence + taches + prime - retenue.
/// Les montants sont calcules ici, en <c>decimal</c>. Payee, elle ne change plus.
/// </summary>
public class Payslip : BasicEntity
{
    public const int NoteMaxLength = 200;

    // EF Core
    private Payslip()
    {
    }

    public Guid TierId { get; private set; }

    /// <summary>Premier jour du mois paye.</summary>
    public DateOnly Month { get; private set; }

    public PayMode Mode { get; private set; }

    public decimal BaseSalary { get; private set; }

    public decimal AbsenceDays { get; private set; }

    public decimal AbsenceAmount { get; private set; }

    public decimal TaskAmount { get; private set; }

    public decimal Bonus { get; private set; }

    public decimal Deduction { get; private set; }

    public decimal NetAmount { get; private set; }

    public string? Note { get; private set; }

    public DateOnly? PaidOn { get; private set; }

    public Guid? PaidBy { get; private set; }

    /// <summary>Derniere « prime pour tous » recue : le meme envoi repete ne l'ajoute pas deux fois.</summary>
    public Guid? LastBonusOperationId { get; private set; }

    public List<PayslipLine> Lines { get; private set; } = [];

    public bool IsPaid => PaidOn is not null;

    public static Payslip Create(Guid tierId, DateOnly month, PayMode mode, decimal baseSalary)
        => new() { TierId = tierId, Month = month, Mode = mode, BaseSalary = baseSalary };

    /// <summary>Saisie et calcul de la fiche.</summary>
    /// <param name="absenceDays">Jours d'absence.</param>
    /// <param name="bonus">Prime.</param>
    /// <param name="deduction">Autre retenue.</param>
    /// <param name="note">Remarque.</param>
    /// <param name="tasks">Taches de la fiche, qui remplacent les precedentes ; <c>null</c> : inchangees.</param>
    public void Apply(decimal absenceDays, decimal bonus, decimal deduction, string? note, IReadOnlyCollection<PayslipTask>? tasks)
    {
        EnsureUnpaid();
        PayrollRules.CheckEntry(Mode, absenceDays, bonus, deduction, note);

        if (tasks is not null)
        {
            Lines.RemoveAll(line => tasks.All(task => task.TaskId != line.TaskId));
            foreach (var task in tasks)
            {
                var existing = Lines.Find(line => line.TaskId == task.TaskId);
                if (existing is null)
                {
                    Lines.Add(new PayslipLine(Id, task));
                }
                else
                {
                    existing.Set(task);
                }
            }
        }

        AbsenceDays = absenceDays;
        Bonus = bonus;
        Deduction = deduction;
        Note = string.IsNullOrWhiteSpace(note) ? null : note.Trim();
        Compute();
    }

    public void AddBonus(decimal amount, Guid operationId)
    {
        EnsureUnpaid();
        if (LastBonusOperationId == operationId)
        {
            return;
        }

        PayrollRules.CheckEntry(Mode, AbsenceDays, Bonus + amount, Deduction, Note);
        Bonus += amount;
        LastBonusOperationId = operationId;
        Compute();
    }

    public void MarkPaid(DateOnly paidOn, Guid by)
    {
        EnsureUnpaid();
        PaidOn = paidOn;
        PaidBy = by;
    }

    public void EnsureUnpaid()
    {
        if (IsPaid)
        {
            throw new DomainRuleException(ErrorCodes.FichePayee, "Cette fiche de paie est payée : elle ne change plus.");
        }
    }

    private void Compute()
    {
        AbsenceAmount = PayrollRules.AbsenceAmount(BaseSalary, AbsenceDays);
        TaskAmount = Lines.Sum(line => line.Amount);
        NetAmount = PayrollRules.Net(BaseSalary, AbsenceAmount, TaskAmount, Bonus, Deduction);
    }
}

/// <summary>Part de tache payee par une fiche. Les parts d'une tache, toutes fiches confondues, ne depassent pas 100 %.</summary>
public class PayslipLine
{
    // EF Core
    private PayslipLine()
    {
    }

    public PayslipLine(Guid payslipId, PayslipTask task)
    {
        Id = Guid.CreateVersion7();
        PayslipId = payslipId;
        TaskId = task.TaskId;
        Set(task);
    }

    public Guid Id { get; private set; }

    public Guid PayslipId { get; private set; }

    public Guid TaskId { get; private set; }

    public decimal Quantity { get; private set; }

    public MeasureUnit Unit { get; private set; }

    public decimal UnitPrice { get; private set; }

    /// <summary>Avancement de la tache quand la ligne a ete saisie, en %.</summary>
    public int Progress { get; private set; }

    /// <summary>Part du salaire de la tache payee par cette fiche, en %.</summary>
    public int Percent { get; private set; }

    public decimal Amount { get; private set; }

    public void Set(PayslipTask task)
    {
        Quantity = task.Quantity;
        Unit = task.Unit;
        UnitPrice = task.UnitPrice;
        Progress = task.Progress;
        Percent = task.Percent;
        Amount = PayrollRules.TaskAmount(task.Quantity, task.UnitPrice, task.PercentBefore, task.Percent);
    }
}
