using Chantier.Core.Entities.Materials;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Materials;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Materials;

/// <summary>
/// Statuts des demandes, <b>communs à tous les chantiers</b> : libellés et couleurs des statuts système, et sous-statuts libres.
/// Les statuts système ne se créent ni ne se suppriment : transitions, droits et calculs n'en dépendent pas.
/// </summary>
[ApiController]
[Route("api/v1/request-statuses")]
[Produces("application/json")]
public sealed class RequestStatusesController(IRequestStatusService statuses) : ControllerBase
{
    /// <summary>Statuts système personnalisés et sous-statuts, dans l'ordre du flux.</summary>
    /// <param name="includeInactive">Inclure les sous-statuts désactivés.</param>
    [HttpGet]
    [HasPermission(PermissionResources.Requests, PermissionActions.View)]
    [ProducesResponseType<RequestStatusCatalogResponse>(StatusCodes.Status200OK)]
    public async Task<ActionResult<RequestStatusCatalogResponse>> Get([FromQuery] bool includeInactive = false, CancellationToken cancellationToken = default)
        => Ok(await statuses.GetAsync(includeInactive, cancellationToken));

    /// <summary>Choisir le libellé et la couleur d'un statut système ; une valeur vide revient à l'origine.</summary>
    [HttpPut("{status}")]
    [HasPermission(PermissionResources.RequestStatuses, PermissionActions.Update)]
    [ProducesResponseType<RequestStatusSettingResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<RequestStatusSettingResponse>> SaveSetting(
        RequestStatus status, [FromBody] RequestStatusSettingRequest request, CancellationToken cancellationToken)
        => Ok(await statuses.SaveSettingAsync(status, request.LabelFr, request.LabelAr, request.Color, cancellationToken));

    /// <summary>Créer un sous-statut. 422 <c>SOUS_STATUT_EXISTANT</c>.</summary>
    [HttpPost("sub-statuses")]
    [HasPermission(PermissionResources.RequestStatuses, PermissionActions.Create)]
    [ProducesResponseType<RequestSubStatusResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RequestSubStatusResponse>> Create([FromBody] CreateSubStatusRequest request, CancellationToken cancellationToken)
    {
        var created = await statuses.CreateAsync(request.ParentStatus!.Value, request.ToInput(), cancellationToken);
        return Created($"/api/v1/request-statuses/sub-statuses/{created.Id}", created);
    }

    /// <summary>Modifier un sous-statut (son statut système ne change pas). 409 si la version est périmée.</summary>
    [HttpPut("sub-statuses/{subStatusId:guid}")]
    [HasPermission(PermissionResources.RequestStatuses, PermissionActions.Update)]
    [ProducesResponseType<RequestSubStatusResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RequestSubStatusResponse>> Update(
        Guid subStatusId, [FromBody] UpdateSubStatusRequest request, CancellationToken cancellationToken)
        => Ok(await statuses.UpdateAsync(subStatusId, request.Version!, request.ToInput(), cancellationToken));

    /// <summary>Désactiver : n'est plus proposé, les demandes qui le portent le gardent. Idempotent.</summary>
    [HttpPost("sub-statuses/{subStatusId:guid}/deactivate")]
    [HasPermission(PermissionResources.RequestStatuses, PermissionActions.Update)]
    [ProducesResponseType<RequestSubStatusResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<RequestSubStatusResponse>> Deactivate(Guid subStatusId, CancellationToken cancellationToken)
        => Ok(await statuses.SetActiveAsync(subStatusId, active: false, cancellationToken));

    /// <summary>Réactiver un sous-statut. Idempotent.</summary>
    [HttpPost("sub-statuses/{subStatusId:guid}/activate")]
    [HasPermission(PermissionResources.RequestStatuses, PermissionActions.Update)]
    [ProducesResponseType<RequestSubStatusResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<RequestSubStatusResponse>> Activate(Guid subStatusId, CancellationToken cancellationToken)
        => Ok(await statuses.SetActiveAsync(subStatusId, active: true, cancellationToken));

    /// <summary>Supprimer un sous-statut qu'aucune demande ne porte. 422 <c>SOUS_STATUT_UTILISE</c>. Idempotent.</summary>
    [HttpDelete("sub-statuses/{subStatusId:guid}")]
    [HasPermission(PermissionResources.RequestStatuses, PermissionActions.Delete)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<IActionResult> Delete(Guid subStatusId, CancellationToken cancellationToken)
    {
        await statuses.DeleteAsync(subStatusId, cancellationToken);
        return NoContent();
    }
}
