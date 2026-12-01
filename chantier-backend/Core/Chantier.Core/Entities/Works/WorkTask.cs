using Chantier.Core.Entities.Common;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;

namespace Chantier.Core.Entities.Works;

/// <summary>
/// Statuts d'une tache (referentiel metier) : A venir, En cours, Terminee, Receptionnee. <c>Cancelled</c> sert a corriger une
/// saisie : rien n'est efface. « Bloquee » viendra avec les problemes (un motif lie a un probleme y est obligatoire).
/// </summary>
public enum WorkTaskStatus
{
    Planned,
    InProgress,
    Done,
    Accepted,
    Cancelled,
}

/// <summary>Valeurs saisies d'une tache : qui, ou, quel metier, combien (avec unite) et pour quand.</summary>
public sealed record WorkTaskFields(
    Guid ZoneId,
    Guid TierId,
    Guid TradeId,
    decimal Quantity,
    MeasureUnit Unit,
    DateOnly PlannedDate,
    string? Note);

/// <summary>
/// Tache d'un chantier (<c>T-001</c>) : une personne realise une quantite d'un metier sur une zone. Une meme personne peut avoir
/// autant de taches que voulu, et une zone plusieurs personnes. Seules les taches terminees ou receptionnees comptent dans le
/// travail realise.
/// </summary>
public class WorkTask : BasicEntity, ISiteScoped
{
    public const int NoteMaxLength = 200;

    // EF Core
    private WorkTask()
    {
    }

    public Guid SiteId { get; private set; }

    public string Number { get; private set; } = string.Empty;

    public Guid? ClientId { get; private set; }

    public Guid ZoneId { get; private set; }

    public Guid TierId { get; private set; }

    public Guid TradeId { get; private set; }

    public decimal QuantityValue { get; private set; }

    public MeasureUnit Unit { get; private set; }

    public DateOnly PlannedDate { get; private set; }

    /// <summary>Date de fin reelle : c'est elle qui range le travail dans un mois.</summary>
    public DateOnly? CompletedOn { get; private set; }

    public WorkTaskStatus Status { get; private set; }

    /// <summary>Avancement en %, de 0 a 100 ; 100 des que la tache est terminee.</summary>
    public int Progress { get; private set; }

    /// <summary>Part du travail deja payee, en % (fiches de paie payees seulement). 100 : la tache est payee.</summary>
    public int PaidPercent { get; private set; }

    public string? Note { get; private set; }

    public string? CancelReason { get; private set; }

    public List<WorkTaskEvent> Events { get; private set; } = [];

    public bool IsEditable => Status is WorkTaskStatus.Planned or WorkTaskStatus.InProgress or WorkTaskStatus.Done;

    public static WorkTask Create(Guid siteId, string number, Guid? clientId, WorkTaskFields fields, Guid by, DateTimeOffset at)
    {
        var task = new WorkTask { SiteId = siteId, Number = number, ClientId = clientId, Status = WorkTaskStatus.Planned };
        task.Apply(fields);
        task.Record(null, WorkTaskStatus.Planned, null, by, at);
        return task;
    }

    /// <param name="fields">Nouvelles valeurs.</param>
    /// <param name="completedOn">Date de fin, pour une tache terminee seulement ; absente : inchangee.</param>
    public void Update(WorkTaskFields fields, DateOnly? completedOn)
    {
        EnsureEditable();
        Apply(fields);
        if (Status == WorkTaskStatus.Done && completedOn is { } date)
        {
            CompletedOn = date;
        }
    }

    public void EnsureEditable()
    {
        if (!IsEditable)
        {
            throw new DomainRuleException(ErrorCodes.TacheVerrouillee, "Cette tâche est réceptionnée ou annulée : elle ne se modifie plus.");
        }
    }

    public void Start(Guid by, DateTimeOffset at) => Move(WorkTaskStatus.InProgress, null, by, at, WorkTaskStatus.Planned);

    /// <summary>Une tache « a venir » passe d'abord « en cours » : les deux changements sont traces.</summary>
    public void Complete(DateOnly completedOn, Guid by, DateTimeOffset at)
    {
        if (Status == WorkTaskStatus.Planned)
        {
            Start(by, at);
        }

        Move(WorkTaskStatus.Done, null, by, at, WorkTaskStatus.InProgress);
        Progress = 100;
        CompletedOn = completedOn;
    }

    /// <summary>Avancement saisi sur le terrain : au-dessus de 0 la tache est en cours, a 100 elle est terminee.</summary>
    /// <param name="percent">De 0 a 100.</param>
    /// <param name="today">Date de fin retenue a 100 %.</param>
    /// <param name="by">Auteur.</param>
    /// <param name="at">Heure du serveur.</param>
    public void SetProgress(int percent, DateOnly today, Guid by, DateTimeOffset at)
    {
        if (percent is < 0 or > 100)
        {
            throw new Exceptions.ValidationException("progress", "L'avancement va de 0 à 100 %.");
        }

        if (Status is not (WorkTaskStatus.Planned or WorkTaskStatus.InProgress))
        {
            throw new DomainRuleException(ErrorCodes.TransitionInterdite, "L'avancement ne se saisit que sur un travail non terminé.");
        }

        if (percent == 100)
        {
            Complete(today, by, at);
            return;
        }

        if (percent > 0 && Status == WorkTaskStatus.Planned)
        {
            Start(by, at);
        }

        if (percent != Progress)
        {
            Progress = percent;
            Record(Status, Status, null, by, at);
        }
    }

    /// <summary>Une fiche de paie payee regle cette part du travail.</summary>
    public void RegisterPayment(int percent) => PaidPercent = Math.Min(100, PaidPercent + percent);

    public void Accept(Guid by, DateTimeOffset at) => Move(WorkTaskStatus.Accepted, null, by, at, WorkTaskStatus.Done);

    /// <param name="reason">Motif obligatoire.</param>
    /// <param name="by">Auteur.</param>
    /// <param name="at">Heure du serveur.</param>
    /// <param name="canCancelAccepted">Une tache receptionnee ne s'annule qu'avec le droit de reception.</param>
    public void Cancel(string? reason, Guid by, DateTimeOffset at, bool canCancelAccepted)
    {
        var trimmed = reason?.Trim();
        if (string.IsNullOrEmpty(trimmed) || trimmed.Length > NoteMaxLength)
        {
            throw new Exceptions.ValidationException("reason", $"Le motif est obligatoire ({NoteMaxLength} caractères au maximum).");
        }

        if (Status == WorkTaskStatus.Accepted && !canCancelAccepted)
        {
            throw new ForbiddenException();
        }

        Move(WorkTaskStatus.Cancelled, trimmed, by, at, WorkTaskStatus.Planned, WorkTaskStatus.InProgress, WorkTaskStatus.Done, WorkTaskStatus.Accepted);
        CancelReason = trimmed;
    }

    private void Move(WorkTaskStatus to, string? reason, Guid by, DateTimeOffset at, params WorkTaskStatus[] from)
    {
        if (!from.Contains(Status))
        {
            throw new DomainRuleException(ErrorCodes.TransitionInterdite, "Ce changement de statut n'est pas autorisé.");
        }

        Record(Status, to, reason, by, at);
        Status = to;
    }

    private void Record(WorkTaskStatus? from, WorkTaskStatus to, string? reason, Guid by, DateTimeOffset at)
        => Events.Add(new WorkTaskEvent(
            Id, from, to, reason, by, at, to is WorkTaskStatus.Done or WorkTaskStatus.Accepted ? 100 : Progress));

    private void Apply(WorkTaskFields fields)
    {
        QuantityRules.Validate(fields.Quantity, fields.Unit);
        var note = string.IsNullOrWhiteSpace(fields.Note) ? null : fields.Note.Trim();
        if (note?.Length > NoteMaxLength)
        {
            throw new Exceptions.ValidationException("note", $"Trop long ({NoteMaxLength} caractères au maximum).");
        }

        ZoneId = fields.ZoneId;
        TierId = fields.TierId;
        TradeId = fields.TradeId;
        QuantityValue = fields.Quantity;
        Unit = fields.Unit;
        PlannedDate = fields.PlannedDate;
        Note = note;
    }
}

/// <summary>Historique d'une tache : qui, quand, ancien statut, nouveau statut, motif.</summary>
public class WorkTaskEvent
{
    // EF Core
    private WorkTaskEvent()
    {
    }

    public WorkTaskEvent(Guid taskId, WorkTaskStatus? from, WorkTaskStatus to, string? reason, Guid by, DateTimeOffset at, int progress)
    {
        Progress = progress;
        // Monotone : deux changements ecrits ensemble se relisent dans l'ordre.
        Id = MonotonicGuid.Next();
        TaskId = taskId;
        FromStatus = from;
        ToStatus = to;
        Reason = reason;
        By = by;
        At = at;
    }

    public Guid Id { get; private set; }

    public Guid TaskId { get; private set; }

    public WorkTaskStatus? FromStatus { get; private set; }

    public WorkTaskStatus ToStatus { get; private set; }

    /// <summary>Avancement au moment du changement ; absent sur l'historique ancien.</summary>
    public int? Progress { get; private set; }

    public string? Reason { get; private set; }

    public Guid By { get; private set; }

    public DateTimeOffset At { get; private set; }
}
