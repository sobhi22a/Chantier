using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Tiers;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Filters;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Tiers;

/// <summary>Personnes (tiers) affectées à un chantier.</summary>
[ApiController]
[SiteScoped]
[Route("api/v1/sites/{siteId:guid}/tiers")]
[Produces("application/json")]
public sealed class SiteTiersController(ISiteTierService siteTiers) : ControllerBase
{
    /// <summary>Personnes affectées au chantier avec leurs métiers.</summary>
    [HttpGet]
    [HasPermission(PermissionResources.SiteTiers, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<SiteTierResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<ItemsResponse<SiteTierResponse>>> List(Guid siteId, CancellationToken cancellationToken)
        => Ok(new ItemsResponse<SiteTierResponse>(await siteTiers.ListAsync(siteId, cancellationToken)));

    /// <summary>Affecter une personne. 201 si créée, 200 si elle l'était déjà. 422 <c>TIERS_INACTIF</c>, <c>CHANTIER_ARCHIVE</c>.</summary>
    [HttpPut("{tierId:guid}")]
    [HasPermission(PermissionResources.SiteTiers, PermissionActions.Update)]
    [ProducesResponseType<SiteTierResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<SiteTierResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<SiteTierResponse>> Assign(Guid siteId, Guid tierId, CancellationToken cancellationToken)
    {
        var result = await siteTiers.AssignAsync(siteId, tierId, cancellationToken);
        return result.Created
            ? Created($"/api/v1/sites/{siteId}/tiers/{tierId}", result.Tier)
            : Ok(result.Tier);
    }

    /// <summary>Retirer une personne du chantier. Idempotent. 422 <c>CHANTIER_ARCHIVE</c>.</summary>
    [HttpDelete("{tierId:guid}")]
    [HasPermission(PermissionResources.SiteTiers, PermissionActions.Update)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<IActionResult> Remove(Guid siteId, Guid tierId, CancellationToken cancellationToken)
    {
        await siteTiers.RemoveAsync(siteId, tierId, cancellationToken);
        return NoContent();
    }
}
