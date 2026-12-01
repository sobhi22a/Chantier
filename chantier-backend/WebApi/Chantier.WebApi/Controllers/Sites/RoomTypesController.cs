using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Sites;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Sites;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Sites;

/// <summary>Types de local des zones, <b>communs à tous les chantiers</b>.</summary>
[ApiController]
[Route("api/v1/room-types")]
[Produces("application/json")]
public sealed class RoomTypesController(IRoomTypeService roomTypes) : ControllerBase
{
    /// <summary>Types de local triés par nom, « Autre » en dernier.</summary>
    /// <param name="includeInactive">Inclure les types désactivés.</param>
    [HttpGet]
    [HasPermission(PermissionResources.RoomTypes, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<RoomTypeResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ItemsResponse<RoomTypeResponse>>> List(
        [FromQuery] bool includeInactive = false,
        CancellationToken cancellationToken = default)
        => Ok(new ItemsResponse<RoomTypeResponse>(await roomTypes.ListAsync(includeInactive, cancellationToken)));

    /// <summary>Créer un type de local. 422 <c>TYPE_LOCAL_EXISTANT</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.RoomTypes, PermissionActions.Create)]
    [ProducesResponseType<RoomTypeResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RoomTypeResponse>> Create([FromBody] CreateRoomTypeRequest request, CancellationToken cancellationToken)
    {
        var created = await roomTypes.CreateAsync(request.ToDto(), cancellationToken);
        return Created($"/api/v1/room-types/{created.Id}", created);
    }

    /// <summary>Renommer un type de local.</summary>
    [HttpPut("{roomTypeId:guid}")]
    [HasPermission(PermissionResources.RoomTypes, PermissionActions.Update)]
    [ProducesResponseType<RoomTypeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RoomTypeResponse>> Update(
        Guid roomTypeId, [FromBody] UpdateRoomTypeRequest request, CancellationToken cancellationToken)
        => Ok(await roomTypes.UpdateAsync(roomTypeId, request.ToDto(), cancellationToken));

    /// <summary>Désactiver : n'est plus proposé, les zones le gardent. 422 <c>TYPE_LOCAL_UTILISE</c> pour « Autre ». Idempotent.</summary>
    [HttpPost("{roomTypeId:guid}/deactivate")]
    [HasPermission(PermissionResources.RoomTypes, PermissionActions.Update)]
    [ProducesResponseType<RoomTypeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RoomTypeResponse>> Deactivate(Guid roomTypeId, CancellationToken cancellationToken)
        => Ok(await roomTypes.SetActiveAsync(roomTypeId, active: false, cancellationToken));

    /// <summary>Réactiver un type de local. Idempotent.</summary>
    [HttpPost("{roomTypeId:guid}/activate")]
    [HasPermission(PermissionResources.RoomTypes, PermissionActions.Update)]
    [ProducesResponseType<RoomTypeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<RoomTypeResponse>> Activate(Guid roomTypeId, CancellationToken cancellationToken)
        => Ok(await roomTypes.SetActiveAsync(roomTypeId, active: true, cancellationToken));

    /// <summary>Supprimer un type ajouté qu'aucune zone n'utilise. 422 <c>TYPE_LOCAL_UTILISE</c>. Idempotent.</summary>
    [HttpDelete("{roomTypeId:guid}")]
    [HasPermission(PermissionResources.RoomTypes, PermissionActions.Delete)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<IActionResult> Delete(Guid roomTypeId, CancellationToken cancellationToken)
    {
        await roomTypes.DeleteAsync(roomTypeId, cancellationToken);
        return NoContent();
    }
}
