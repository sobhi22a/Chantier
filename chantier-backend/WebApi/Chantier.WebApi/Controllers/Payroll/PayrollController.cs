using Chantier.Core.Exports;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Payroll;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Payroll;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Payroll;

/// <summary>Paie des ouvriers (au mois ou à la tâche), tous chantiers confondus.</summary>
[ApiController]
[Route("api/v1/payroll")]
[Produces("application/json")]
public sealed class PayrollController(IPayrollService payroll) : ControllerBase
{
    /// <summary>Paie d'un mois : une ligne par personne, avec sa fiche et le travail restant à payer.</summary>
    /// <param name="month">Mois (<c>AAAA-MM</c>).</param>
    /// <param name="kind">Ouvriers ou utilisateurs seulement ; absent : tout le monde.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType<PayrollMonthResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<PayrollMonthResponse>> Month(
        [FromQuery] string? month, [FromQuery] PayrollPersonKind? kind, CancellationToken cancellationToken)
        => Ok(await payroll.MonthAsync(month, kind, cancellationToken));

    /// <summary>La paie d'un mois dans un classeur Excel : personnes, totaux et détail des tâches.</summary>
    /// <param name="month">Mois (<c>AAAA-MM</c>).</param>
    /// <param name="kind">Ouvriers ou utilisateurs seulement ; absent : tout le monde.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("export")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<IActionResult> Export(
        [FromQuery] string? month, [FromQuery] PayrollPersonKind? kind, CancellationToken cancellationToken)
    {
        var export = await payroll.ExportAsync(month, kind, cancellationToken);
        // Salaires : jamais conserves par un cache.
        Response.Headers.CacheControl = "no-store";
        return File(export.Content, XlsxWorkbook.ContentType, export.FileName);
    }

    /// <summary>Façon de payer une personne.</summary>
    [HttpGet("workers/{tierId:guid}")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType<TierPayResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<TierPayResponse>> GetSettings(Guid tierId, CancellationToken cancellationToken)
        => Ok(await payroll.GetSettingsAsync(tierId, cancellationToken));

    /// <summary>Tâches d'une personne : ce qui reste à payer, la fiche du mois et l'historique des paiements.</summary>
    /// <param name="tierId">Personne.</param>
    /// <param name="month">Mois (<c>AAAA-MM</c>).</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("workers/{tierId:guid}/tasks")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType<PayrollTasksResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<PayrollTasksResponse>> Tasks(
        Guid tierId, [FromQuery] string? month, CancellationToken cancellationToken)
        => Ok(await payroll.TasksAsync(tierId, month, cancellationToken));

    /// <summary>
    /// Régler la paie d'une personne et, au besoin, mettre des tâches sur la fiche d'un mois. 422 <c>POURCENTAGE_INVALIDE</c>,
    /// <c>FICHE_PAYEE</c>.
    /// </summary>
    [HttpPut("workers/{tierId:guid}")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Update)]
    [ProducesResponseType<TierPayResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<TierPayResponse>> SetSettings(
        Guid tierId, [FromBody] SetTierPayRequest request, CancellationToken cancellationToken)
        => Ok(await payroll.SetSettingsAsync(tierId, request.ToDto(), cancellationToken));

    /// <summary>Fiches d'une personne, les plus récentes d'abord (cinq ans).</summary>
    [HttpGet("workers/{tierId:guid}/payslips")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<PayslipResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<ItemsResponse<PayslipResponse>>> History(Guid tierId, CancellationToken cancellationToken)
        => Ok(new ItemsResponse<PayslipResponse>(await payroll.HistoryAsync(tierId, cancellationToken)));

    /// <summary>Détail d'une fiche.</summary>
    [HttpGet("payslips/{payslipId:guid}")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType<PayslipResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<PayslipResponse>> Get(Guid payslipId, CancellationToken cancellationToken)
        => Ok(await payroll.GetAsync(payslipId, cancellationToken));

    /// <summary>Établir une fiche. Une par personne et par mois : si elle existe, elle est renvoyée telle quelle.</summary>
    [HttpPost("payslips")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Create)]
    [ProducesResponseType<PayslipResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<PayslipResponse>> Create([FromBody] CreatePayslipRequest request, CancellationToken cancellationToken)
        => Ok(await payroll.CreateAsync(request.ToDto(), cancellationToken));

    /// <summary>Modifier une fiche non payée (absences, prime, retenue) ; ses tâches ne changent pas. 422 <c>FICHE_PAYEE</c>.</summary>
    [HttpPut("payslips/{payslipId:guid}")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Update)]
    [ProducesResponseType<PayslipResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<PayslipResponse>> Update(
        Guid payslipId, [FromBody] UpdatePayslipRequest request, CancellationToken cancellationToken)
        => Ok(await payroll.UpdateAsync(payslipId, request.ToDto(), cancellationToken));

    /// <summary>Marquer payée (définitif). Renvoyer l'appel sur une fiche payée ne change rien.</summary>
    [HttpPost("payslips/{payslipId:guid}/pay")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Approve)]
    [ProducesResponseType<PayslipResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    public async Task<ActionResult<PayslipResponse>> Pay(
        Guid payslipId, [FromBody] PayPayslipRequest request, CancellationToken cancellationToken)
        => Ok(await payroll.PayAsync(payslipId, request.Version!, request.PaidOn, cancellationToken));

    /// <summary>Supprimer une fiche non payée : ses tâches redeviennent à payer. Idempotent. 422 <c>FICHE_PAYEE</c>.</summary>
    [HttpDelete("payslips/{payslipId:guid}")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Update)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<IActionResult> Delete(Guid payslipId, CancellationToken cancellationToken)
    {
        await payroll.DeleteAsync(payslipId, cancellationToken);
        return NoContent();
    }

    /// <summary>Fiches pour toutes les personnes réglées qui n'en ont pas pour ce mois.</summary>
    [HttpPost("generate")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Create)]
    [ProducesResponseType<PayrollGenerationResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<PayrollGenerationResponse>> Generate(
        [FromBody] GeneratePayrollRequest request, CancellationToken cancellationToken)
        => Ok(await payroll.GenerateAsync(request.Month, cancellationToken));

    /// <summary>Prime pour toutes les fiches non payées d'un mois.</summary>
    [HttpPost("bonus")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Update)]
    [ProducesResponseType<PayrollBonusResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<PayrollBonusResponse>> Bonus([FromBody] PayrollBonusRequest request, CancellationToken cancellationToken)
        => Ok(await payroll.AddBonusAsync(request.Month, request.Amount!.Value, request.OperationId!.Value, cancellationToken));
}
