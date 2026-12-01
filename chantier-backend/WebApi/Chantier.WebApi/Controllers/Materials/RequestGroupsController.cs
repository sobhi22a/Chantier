using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Filters;
using Chantier.WebApi.Models.Materials;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Materials;

/// <summary>
/// Demandes de plusieurs produits : un en-tête (<c>DEM-nnn</c>) et ses lignes. Chaque ligne se suit ensuite comme une demande
/// (<c>/requests/{requestId}</c> : validation, commande, livraisons). Un chantier non affecté est introuvable (404).
/// </summary>
[ApiController]
[SiteScoped]
[Route("api/v1/sites/{siteId:guid}/request-groups")]
[Produces("application/json")]
public sealed class RequestGroupsController(IRequestService requests) : ControllerBase
{
    /// <summary>
    /// Signaler plusieurs besoins d'un coup, sous un seul numéro. Tout ou rien : la moindre ligne refusée refuse la demande, sans consommer de numéro
    /// (<c>errors</c> : <c>lines[i]</c> avec son code, ou <c>lines[i].champ</c>). Un même <c>clientId</c> renvoyé donne 200 et la même demande.
    /// </summary>
    [HttpPost]
    [HasPermission(PermissionResources.Requests, PermissionActions.Create)]
    [ProducesResponseType<RequestGroupResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<RequestGroupResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RequestGroupResponse>> Create(Guid siteId, [FromBody] CreateRequestGroupRequest request, CancellationToken cancellationToken)
    {
        var result = await requests.CreateGroupAsync(siteId, request.ToDto(), cancellationToken);
        return StatusCode(result.Created ? StatusCodes.Status201Created : StatusCodes.Status200OK, result.Group);
    }
}
