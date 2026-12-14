using System.ComponentModel.DataAnnotations;
using Chantier.Core.Attendances;
using Chantier.Core.Entities.Attendances;

namespace Chantier.WebApi.Models.Payroll;

/// <summary>Écart de pointage d'une personne à une date.</summary>
public sealed class SetAttendanceRequest
{
    /// <summary>Absent, demi-journée ou retard.</summary>
    /// <example>Absent</example>
    [Required(ErrorMessage = "Le champ est obligatoire.")]
    public AttendanceType? Type { get; set; }

    /// <summary>Motif ou remarque.</summary>
    [StringLength(Attendance.NoteMaxLength, ErrorMessage = "Trop long (200 caractères au maximum).")]
    public string? Note { get; set; }

    public SetAttendanceDto ToDto() => new(Type!.Value, Note);
}
