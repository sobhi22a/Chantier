using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Payroll;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Payroll;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Payroll;

/// <summary>Prix par défaut des unités, repris par la paie.</summary>
[ApiController]
[Route("api/v1/payroll/unit-rates")]
[Produces("application/json")]
public sealed class UnitRatesController(IUnitRateService unitRates) : ControllerBase
{
    /// <summary>Prix par défaut, dans l'ordre des unités.</summary>
    [HttpGet]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<UnitRateResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ItemsResponse<UnitRateResponse>>> List(CancellationToken cancellationToken)
        => Ok(new ItemsResponse<UnitRateResponse>(await unitRates.ListAsync(cancellationToken)));

    /// <summary>Donner un prix à une unité. 422 <c>PRIX_UNITE_EXISTANT</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Update)]
    [ProducesResponseType<UnitRateResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<UnitRateResponse>> Create([FromBody] CreateUnitRateRequest request, CancellationToken cancellationToken)
    {
        var created = await unitRates.CreateAsync(request.Unit, request.UnitPrice, cancellationToken);
        return Created($"/api/v1/payroll/unit-rates/{created.Id}", created);
    }

    /// <summary>Changer le prix d'une unité.</summary>
    [HttpPut("{unitRateId:guid}")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Update)]
    [ProducesResponseType<UnitRateResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    public async Task<ActionResult<UnitRateResponse>> Update(
        Guid unitRateId, [FromBody] UpdateUnitRateRequest request, CancellationToken cancellationToken)
        => Ok(await unitRates.UpdateAsync(unitRateId, request.Version!, request.UnitPrice, cancellationToken));

    /// <summary>Retirer le prix par défaut d'une unité. Idempotent.</summary>
    [HttpDelete("{unitRateId:guid}")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.Update)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Delete(Guid unitRateId, CancellationToken cancellationToken)
    {
        await unitRates.DeleteAsync(unitRateId, cancellationToken);
        return NoContent();
    }
}
