using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Sites;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Sites;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Sites;

/// <summary>Types d'ouvrage des chantiers, <b>communs à tous les chantiers</b>.</summary>
[ApiController]
[Route("api/v1/site-types")]
[Produces("application/json")]
public sealed class SiteTypesController(ISiteTypeService siteTypes) : ControllerBase
{
    /// <summary>Types d'ouvrage triés par nom, « Autre » en dernier.</summary>
    /// <param name="includeInactive">Inclure les types désactivés.</param>
    [HttpGet]
    [HasPermission(PermissionResources.SiteTypes, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<SiteTypeResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ItemsResponse<SiteTypeResponse>>> List(
        [FromQuery] bool includeInactive = false,
        CancellationToken cancellationToken = default)
        => Ok(new ItemsResponse<SiteTypeResponse>(await siteTypes.ListAsync(includeInactive, cancellationToken)));

    /// <summary>Créer un type d'ouvrage. 422 <c>TYPE_OUVRAGE_EXISTANT</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.SiteTypes, PermissionActions.Create)]
    [ProducesResponseType<SiteTypeResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<SiteTypeResponse>> Create([FromBody] CreateSiteTypeRequest request, CancellationToken cancellationToken)
    {
        var created = await siteTypes.CreateAsync(request.ToDto(), cancellationToken);
        return Created($"/api/v1/site-types/{created.Id}", created);
    }

    /// <summary>Renommer un type d'ouvrage.</summary>
    [HttpPut("{siteTypeId:guid}")]
    [HasPermission(PermissionResources.SiteTypes, PermissionActions.Update)]
    [ProducesResponseType<SiteTypeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<SiteTypeResponse>> Update(
        Guid siteTypeId, [FromBody] UpdateSiteTypeRequest request, CancellationToken cancellationToken)
        => Ok(await siteTypes.UpdateAsync(siteTypeId, request.ToDto(), cancellationToken));

    /// <summary>Désactiver : n'est plus proposé, les chantiers le gardent. 422 <c>TYPE_OUVRAGE_UTILISE</c> pour « Autre ». Idempotent.</summary>
    [HttpPost("{siteTypeId:guid}/deactivate")]
    [HasPermission(PermissionResources.SiteTypes, PermissionActions.Update)]
    [ProducesResponseType<SiteTypeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<SiteTypeResponse>> Deactivate(Guid siteTypeId, CancellationToken cancellationToken)
        => Ok(await siteTypes.SetActiveAsync(siteTypeId, active: false, cancellationToken));

    /// <summary>Réactiver un type d'ouvrage. Idempotent.</summary>
    [HttpPost("{siteTypeId:guid}/activate")]
    [HasPermission(PermissionResources.SiteTypes, PermissionActions.Update)]
    [ProducesResponseType<SiteTypeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<SiteTypeResponse>> Activate(Guid siteTypeId, CancellationToken cancellationToken)
        => Ok(await siteTypes.SetActiveAsync(siteTypeId, active: true, cancellationToken));

    /// <summary>Supprimer un type ajouté qu'aucun chantier n'utilise. 422 <c>TYPE_OUVRAGE_UTILISE</c>. Idempotent.</summary>
    [HttpDelete("{siteTypeId:guid}")]
    [HasPermission(PermissionResources.SiteTypes, PermissionActions.Delete)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<IActionResult> Delete(Guid siteTypeId, CancellationToken cancellationToken)
    {
        await siteTypes.DeleteAsync(siteTypeId, cancellationToken);
        return NoContent();
    }
}
