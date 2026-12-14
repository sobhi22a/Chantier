using Chantier.Core.Entities.Attendances;
using Chantier.Core.Payroll;

namespace Chantier.Core.Attendances;

public sealed record SetAttendanceDto(AttendanceType Type, string? Note);

/// <summary>Un écart de pointage.</summary>
/// <param name="RecordedByName">Auteur de la dernière saisie.</param>
/// <param name="RecordedAt">Date de la dernière saisie.</param>
public sealed record AttendanceMarkResponse(
    DateOnly Date, AttendanceType Type, string? Note, string? RecordedByName, DateTimeOffset RecordedAt);

/// <summary>Pointage d'une personne à une date, tel que synchronisé avec le téléphone.</summary>
/// <param name="Id">Absent quand la personne est présente (aucune ligne).</param>
/// <param name="Type">Absent : la personne est présente.</param>
/// <param name="Version">Version serveur de la ligne ; absente sans ligne.</param>
public sealed record SyncAttendanceData(
    Guid? Id, Guid TierId, DateOnly Date, AttendanceType? Type, string? Note, string? RecordedByName, string? Version);

/// <summary>Une personne dans le pointage d'un mois.</summary>
/// <param name="AbsenceDays">Jours d'absence du mois (une demi-journée compte 0,5).</param>
/// <param name="LateCount">Nombre de retards.</param>
/// <param name="Marks">Jours qui ne sont pas des jours de présence.</param>
public sealed record AttendanceRow(
    Guid TierId,
    PayrollPersonKind Kind,
    string FullName,
    bool IsActive,
    decimal AbsenceDays,
    int LateCount,
    IReadOnlyList<AttendanceMarkResponse> Marks);

/// <param name="Month">Mois (<c>AAAA-MM</c>).</param>
/// <param name="Today">Date du jour à Alger : aucun pointage après elle.</param>
public sealed record AttendanceMonthResponse(string Month, DateOnly Today, IReadOnlyList<AttendanceRow> Rows);

public interface IAttendanceService
{
    /// <summary>Les personnes des chantiers de l'utilisateur, avec leurs écarts du mois.</summary>
    Task<AttendanceMonthResponse> MonthAsync(string? month, PayrollPersonKind? kind = null, CancellationToken cancellationToken = default);

    /// <summary>État d'une personne à une date ; <c>INTROUVABLE</c> si elle n'est pas de mes chantiers.</summary>
    Task<SyncAttendanceData> FindAsync(Guid tierId, DateOnly date, CancellationToken cancellationToken = default);

    /// <summary>Signale une absence, une demi-journée ou un retard ; remplace la saisie du même jour.</summary>
    Task<AttendanceMarkResponse> SetAsync(Guid tierId, DateOnly date, SetAttendanceDto dto, CancellationToken cancellationToken = default);

    /// <summary>Remet la personne présente ce jour-là. Idempotent.</summary>
    Task RemoveAsync(Guid tierId, DateOnly date, CancellationToken cancellationToken = default);
}
