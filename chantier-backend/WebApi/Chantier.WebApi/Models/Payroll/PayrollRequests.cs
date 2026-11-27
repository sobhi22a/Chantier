using System.ComponentModel.DataAnnotations;
using Chantier.Core.Entities.Payroll;
using Chantier.Core.Materials;
using Chantier.Core.Payroll;

namespace Chantier.WebApi.Models.Payroll;

/// <summary>Prix unitaire d'un métier.</summary>
public sealed class PayRateBody
{
    /// <summary>Métier.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TradeId { get; set; }

    /// <summary>Unité payée.</summary>
    /// <example>m2</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public MeasureUnit? Unit { get; set; }

    /// <summary>Prix d'une unité en DZD, supérieur à 0.</summary>
    /// <example>350</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? UnitPrice { get; set; }
}

/// <summary>Une tâche choisie pour la fiche.</summary>
public sealed class TaskPaymentBody
{
    /// <summary>Tâche.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TaskId { get; set; }

    /// <summary>Prix d'une unité en DZD pour cette tâche.</summary>
    /// <example>350</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? UnitPrice { get; set; }

    /// <summary>Avancement de la tâche, en % ; absent : inchangé.</summary>
    public int? Progress { get; set; }

    /// <summary>Part du salaire de la tâche à payer sur cette fiche, en %.</summary>
    /// <example>50</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public int? Percent { get; set; }
}

/// <summary>Tâches de la fiche d'un mois ; la liste remplace celles déjà sur la fiche.</summary>
public sealed class TaskPaymentRequest
{
    /// <summary>Mois (<c>AAAA-MM</c>).</summary>
    /// <example>2026-11</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public string? Month { get; set; }

    /// <summary>Version de la fiche du mois ; absente s'il n'y en a pas.</summary>
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? SlipVersion { get; set; }

    /// <summary>Tâches de la fiche.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [MaxLength(500, ErrorMessage = "Trop de tâches (500 au maximum).")]
    public List<TaskPaymentBody>? Tasks { get; set; }

    public TaskPaymentDto ToDto() => new(
        Month, SlipVersion,
        (Tasks ?? []).Select(task => new TaskPaymentInput(task.TaskId ?? Guid.Empty, task.UnitPrice, task.Progress, task.Percent)).ToList());
}

/// <summary>Façon de payer une personne.</summary>
public sealed class SetTierPayRequest
{
    /// <summary>Version lue avec le réglage ; absente pour le premier réglage.</summary>
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Au mois ou à la tâche.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public PayMode? Mode { get; set; }

    /// <summary>Salaire mensuel en DZD (au mois).</summary>
    public decimal? MonthlySalary { get; set; }

    /// <summary>Tâches terminées à partir de cette date (à la tâche).</summary>
    /// <example>2026-11-01</example>
    public DateOnly? TaskPayFrom { get; set; }

    /// <summary>Prix unitaires (à la tâche).</summary>
    [MaxLength(100, ErrorMessage = "Trop de prix (100 au maximum).")]
    public List<PayRateBody>? Rates { get; set; }

    /// <summary>Tâches à mettre sur la fiche d'un mois (à la tâche) ; absent : aucune fiche ne change.</summary>
    public TaskPaymentRequest? Payment { get; set; }

    public SetTierPayDto ToDto() => new(
        Version, Mode, MonthlySalary, TaskPayFrom,
        (Rates ?? []).Select(rate => new PayRateInput(rate.TradeId ?? Guid.Empty, rate.Unit, rate.UnitPrice)).ToList(),
        Payment?.ToDto());
}

/// <summary>Établir la fiche de paie d'une personne pour un mois.</summary>
public sealed class CreatePayslipRequest
{
    /// <summary>Personne.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TierId { get; set; }

    /// <summary>Mois payé (<c>AAAA-MM</c>).</summary>
    /// <example>2026-11</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public string? Month { get; set; }

    /// <summary>Jours d'absence (au mois), un jour = salaire / 26.</summary>
    public decimal AbsenceDays { get; set; }

    /// <summary>Prime en DZD.</summary>
    public decimal Bonus { get; set; }

    /// <summary>Autre retenue en DZD (avance, casse…).</summary>
    public decimal Deduction { get; set; }

    /// <summary>Remarque.</summary>
    [StringLength(Payslip.NoteMaxLength, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    public CreatePayslipDto ToDto() => new(TierId!.Value, Month, AbsenceDays, Bonus, Deduction, Note);
}

/// <summary>Modifier une fiche non payée ; ses tâches ne changent pas.</summary>
public sealed class UpdatePayslipRequest
{
    /// <summary>Version lue avec la fiche.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Jours d'absence.</summary>
    public decimal AbsenceDays { get; set; }

    /// <summary>Prime.</summary>
    public decimal Bonus { get; set; }

    /// <summary>Autre retenue.</summary>
    public decimal Deduction { get; set; }

    /// <summary>Remarque.</summary>
    [StringLength(Payslip.NoteMaxLength, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    public UpdatePayslipDto ToDto() => new(Version!, AbsenceDays, Bonus, Deduction, Note);
}

/// <summary>Marquer une fiche payée.</summary>
public sealed class PayPayslipRequest
{
    /// <summary>Version lue : le montant payé est celui affiché.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Date du paiement, jamais dans le futur.</summary>
    /// <example>2026-11-26</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public DateOnly? PaidOn { get; set; }
}

/// <summary>Établir les fiches de toutes les personnes réglées qui n'en ont pas.</summary>
public sealed class GeneratePayrollRequest
{
    /// <summary>Mois (<c>AAAA-MM</c>).</summary>
    /// <example>2026-11</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public string? Month { get; set; }
}

/// <summary>Ajouter une prime à toutes les fiches non payées d'un mois.</summary>
public sealed class PayrollBonusRequest
{
    /// <summary>Mois (<c>AAAA-MM</c>).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public string? Month { get; set; }

    /// <summary>Prime en DZD.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? Amount { get; set; }

    /// <summary>Identifiant de la saisie : le même envoi répété n'ajoute rien de plus.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? OperationId { get; set; }
}

/// <summary>Prix par défaut d'une unité.</summary>
public sealed class CreateUnitRateRequest
{
    /// <summary>Unité.</summary>
    /// <example>m2</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public MeasureUnit? Unit { get; set; }

    /// <summary>Prix d'une unité en DZD, supérieur à 0.</summary>
    /// <example>350</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? UnitPrice { get; set; }
}

/// <summary>Changer le prix par défaut d'une unité.</summary>
public sealed class UpdateUnitRateRequest
{
    /// <summary>Version lue avec le prix ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Prix d'une unité en DZD, supérieur à 0.</summary>
    /// <example>400</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? UnitPrice { get; set; }
}
