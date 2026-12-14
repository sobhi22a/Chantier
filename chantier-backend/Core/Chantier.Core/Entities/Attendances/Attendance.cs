using Chantier.Core.Entities.Common;
using Chantier.Core.Validation;

namespace Chantier.Core.Entities.Attendances;

/// <summary>Ecart de pointage : une personne sans ligne ce jour-la est presente.</summary>
public enum AttendanceType
{
    Absent,
    HalfDay,
    Late,
}

/// <summary>Absence, demi-journee ou retard d'une personne a une date. Une seule ligne active par personne et par jour.</summary>
public class Attendance : BasicEntity
{
    public const int NoteMaxLength = 200;

    // EF Core
    private Attendance()
    {
    }

    public Guid TierId { get; private set; }

    public DateOnly Date { get; private set; }

    public AttendanceType Type { get; private set; }

    public string? Note { get; private set; }

    public static Attendance Create(Guid tierId, DateOnly date, AttendanceType type, string? note)
    {
        var mark = new Attendance { TierId = tierId, Date = date };
        mark.Set(type, note);
        return mark;
    }

    public void Set(AttendanceType type, string? note)
    {
        var errors = new ErrorCollector();
        if (!Enum.IsDefined(type))
        {
            errors.Add("type", "Type inconnu.");
        }

        if (note?.Trim().Length > NoteMaxLength)
        {
            errors.Add("note", $"Trop long ({NoteMaxLength} caractères au maximum).");
        }

        errors.ThrowIfAny();

        Type = type;
        Note = string.IsNullOrWhiteSpace(note) ? null : note.Trim();
    }

    /// <summary>Jours non travailles que vaut un ecart : un retard ne retire rien.</summary>
    public static decimal DaysOf(AttendanceType type) => type switch
    {
        AttendanceType.Absent => 1m,
        AttendanceType.HalfDay => 0.5m,
        _ => 0m,
    };
}
