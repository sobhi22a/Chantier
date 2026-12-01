using System.ComponentModel.DataAnnotations;
using Chantier.Core.Entities.Works;
using Chantier.Core.Materials;
using Chantier.Core.Works;

namespace Chantier.WebApi.Models.Works;

/// <summary>Une zone et la quantité à y réaliser.</summary>
public sealed class WorkTaskLineBody
{
    /// <summary>Identifiant généré par le client : le même envoi répété ne crée pas une seconde tâche.</summary>
    public Guid? ClientId { get; set; }

    /// <summary>Zone du chantier.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? ZoneId { get; set; }

    /// <summary>Quantité, supérieure à 0, 3 décimales au plus.</summary>
    /// <example>48.5</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? Quantity { get; set; }
}

/// <summary>Confier à une personne un métier sur une ou plusieurs zones : une tâche numérotée par zone.</summary>
public sealed class CreateWorkTasksRequest
{
    /// <summary>Personne, affectée au chantier.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TierId { get; set; }

    /// <summary>Métier de la tâche, parmi ceux de la personne.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TradeId { get; set; }

    /// <summary>Unité des quantités.</summary>
    /// <example>m2</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public MeasureUnit? Unit { get; set; }

    /// <summary>Date prévue (complète).</summary>
    /// <example>2026-11-26</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public DateOnly? PlannedDate { get; set; }

    /// <summary>Date de fin, si le travail est déjà fait ; jamais dans le futur.</summary>
    public DateOnly? CompletedOn { get; set; }

    /// <summary>Remarque.</summary>
    [StringLength(WorkTask.NoteMaxLength, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    /// <summary>Une ligne par zone (1 à 100).</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public List<WorkTaskLineBody>? Lines { get; set; }

    public CreateWorkTasksDto ToDto() => new(
        TierId!.Value, TradeId!.Value, Unit, PlannedDate, CompletedOn, Note,
        Lines!.Select(line => new WorkTaskLine(line.ClientId, line.ZoneId ?? Guid.Empty, line.Quantity)).ToList());
}

/// <summary>Modification d'une tâche non réceptionnée ni annulée.</summary>
public sealed class UpdateWorkTaskRequest
{
    /// <summary>Version lue avec la tâche ; une version périmée donne 409 <c>CONFLIT_VERSION</c>.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(30, ErrorMessage = "La version est invalide.")]
    public string? Version { get; set; }

    /// <summary>Zone.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? ZoneId { get; set; }

    /// <summary>Personne.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TierId { get; set; }

    /// <summary>Métier.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public Guid? TradeId { get; set; }

    /// <summary>Quantité.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public decimal? Quantity { get; set; }

    /// <summary>Unité.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public MeasureUnit? Unit { get; set; }

    /// <summary>Date prévue.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public DateOnly? PlannedDate { get; set; }

    /// <summary>Date de fin (tâche terminée seulement) ; absente : inchangée.</summary>
    public DateOnly? CompletedOn { get; set; }

    /// <summary>Remarque.</summary>
    [StringLength(WorkTask.NoteMaxLength, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    public UpdateWorkTaskDto ToDto() => new(Version!, ZoneId!.Value, TierId!.Value, TradeId!.Value, Quantity, Unit, PlannedDate, CompletedOn, Note);
}

/// <summary>Fin d'une tâche.</summary>
public sealed class CompleteTaskBody
{
    /// <summary>Date de fin réelle, jamais dans le futur.</summary>
    /// <example>2026-11-26</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public DateOnly? CompletedOn { get; set; }
}

/// <summary>Avancement d'une tâche.</summary>
public sealed class TaskProgressBody
{
    /// <summary>Pourcentage réalisé, de 0 à 100.</summary>
    /// <example>60</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [Range(0, 100, ErrorMessage = "L'avancement va de 0 à 100 %.")]
    public int? Progress { get; set; }
}

/// <summary>Annulation d'une tâche.</summary>
public sealed class CancelTaskBody
{
    /// <summary>Motif obligatoire.</summary>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    [StringLength(WorkTask.NoteMaxLength, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Reason { get; set; }
}
