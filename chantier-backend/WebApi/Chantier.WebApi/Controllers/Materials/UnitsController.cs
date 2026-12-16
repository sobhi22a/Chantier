using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Materials;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Materials;

/// <summary>
/// Unités de mesure (mètre carré, tonne...), <b>communes à tous les chantiers</b>. Les noms et symboles se modifient ; les codes et
/// les conversions (sac, kg, T) restent ceux du contrat.
/// </summary>
[ApiController]
[Route("api/v1/units")]
[Produces("application/json")]
public sealed class UnitsController(IUnitService units) : ControllerBase
{
    /// <summary>Unités, dans l'ordre du contrat.</summary>
    /// <param name="includeInactive">Inclure les unités désactivées.</param>
    [HttpGet]
    [HasPermission(PermissionResources.Units, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<UnitResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ItemsResponse<UnitResponse>>> List(
        [FromQuery] bool includeInactive = false,
        CancellationToken cancellationToken = default)
        => Ok(new ItemsResponse<UnitResponse>(await units.ListAsync(includeInactive, cancellationToken)));

    /// <summary>Modifier les noms et symboles d'une unité. 422 <c>UNITE_EXISTANTE</c> si le nom est pris.</summary>
    [HttpPut("{unitId:guid}")]
    [HasPermission(PermissionResources.Units, PermissionActions.Update)]
    [ProducesResponseType<UnitResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<UnitResponse>> Update(Guid unitId, [FromBody] UpdateUnitRequest request, CancellationToken cancellationToken)
        => Ok(await units.UpdateAsync(unitId, request.ToDto(), cancellationToken));

    /// <summary>Désactiver une unité : elle n'est plus proposée à la saisie, les quantités existantes la gardent. Idempotent.</summary>
    [HttpPost("{unitId:guid}/deactivate")]
    [HasPermission(PermissionResources.Units, PermissionActions.Update)]
    [ProducesResponseType<UnitResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<UnitResponse>> Deactivate(Guid unitId, CancellationToken cancellationToken)
        => Ok(await units.SetActiveAsync(unitId, active: false, cancellationToken));

    /// <summary>Réactiver une unité. Idempotent.</summary>
    [HttpPost("{unitId:guid}/activate")]
    [HasPermission(PermissionResources.Units, PermissionActions.Update)]
    [ProducesResponseType<UnitResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<UnitResponse>> Activate(Guid unitId, CancellationToken cancellationToken)
        => Ok(await units.SetActiveAsync(unitId, active: true, cancellationToken));
}
