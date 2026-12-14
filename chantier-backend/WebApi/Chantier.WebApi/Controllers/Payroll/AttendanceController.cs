using Chantier.Core.Attendances;
using Chantier.Core.Identity;
using Chantier.Core.Payroll;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Payroll;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Payroll;

/// <summary>Pointage mensuel : absences, demi-journées et retards des ouvriers et des utilisateurs.</summary>
[ApiController]
[Route("api/v1/attendance")]
[Produces("application/json")]
public sealed class AttendanceController(IAttendanceService attendance) : ControllerBase
{
    /// <summary>Pointage d'un mois : les personnes de mes chantiers et leurs écarts.</summary>
    /// <param name="month">Mois (<c>AAAA-MM</c>).</param>
    /// <param name="kind">Ouvriers ou utilisateurs seulement ; absent : tout le monde.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet]
    [HasPermission(PermissionResources.Attendance, PermissionActions.View)]
    [ProducesResponseType<AttendanceMonthResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<AttendanceMonthResponse>> Month(
        [FromQuery] string? month, [FromQuery] PayrollPersonKind? kind, CancellationToken cancellationToken)
        => Ok(await attendance.MonthAsync(month, kind, cancellationToken));

    // La date est complete (AAAA-MM-JJ) : « 2026-09 » serait sinon lu comme le 1er du mois.
    /// <summary>Signaler une absence, une demi-journée ou un retard. Renvoyer l'appel ne crée pas de doublon.</summary>
    [HttpPut("{tierId:guid}/{date:regex(^\\d{{4}}-\\d{{2}}-\\d{{2}}$)}")]
    [HasPermission(PermissionResources.Attendance, PermissionActions.Update)]
    [ProducesResponseType<AttendanceMarkResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<AttendanceMarkResponse>> Set(
        Guid tierId, DateOnly date, [FromBody] SetAttendanceRequest request, CancellationToken cancellationToken)
        => Ok(await attendance.SetAsync(tierId, date, request.ToDto(), cancellationToken));

    /// <summary>Remettre la personne présente ce jour-là. Idempotent.</summary>
    [HttpDelete("{tierId:guid}/{date:regex(^\\d{{4}}-\\d{{2}}-\\d{{2}}$)}")]
    [HasPermission(PermissionResources.Attendance, PermissionActions.Update)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<IActionResult> Delete(Guid tierId, DateOnly date, CancellationToken cancellationToken)
    {
        await attendance.RemoveAsync(tierId, date, cancellationToken);
        return NoContent();
    }
}
