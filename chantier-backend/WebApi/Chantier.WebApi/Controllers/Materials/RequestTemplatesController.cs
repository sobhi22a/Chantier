using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Materials;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Materials;

/// <summary>Modèles de demande (« Coulage de dalle »), <b>communs à tous les chantiers</b> : des produits et leurs quantités, repris à la saisie.</summary>
[ApiController]
[Route("api/v1/request-templates")]
[Produces("application/json")]
public sealed class RequestTemplatesController(IRequestTemplateService templates) : ControllerBase
{
    /// <summary>Tous les modèles, par nom.</summary>
    [HttpGet]
    [HasPermission(PermissionResources.Requests, PermissionActions.View)]
    [ProducesResponseType<IReadOnlyList<RequestTemplateResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<RequestTemplateResponse>>> List(CancellationToken cancellationToken)
        => Ok(await templates.ListAsync(cancellationToken));

    /// <summary>Enregistrer un modèle. 422 <c>MODELE_EXISTANT</c>, ou la règle de la ligne refusée.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.RequestTemplates, PermissionActions.Create)]
    [ProducesResponseType<RequestTemplateResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RequestTemplateResponse>> Create([FromBody] CreateRequestTemplateRequest request, CancellationToken cancellationToken)
    {
        var created = await templates.CreateAsync(request.Name, (request.Lines ?? []).Select(line => line.ToInput()).ToList(), cancellationToken);
        return Created($"/api/v1/request-templates/{created.Id}", created);
    }

    /// <summary>Supprimer un modèle ; déjà supprimé : 204.</summary>
    [HttpDelete("{templateId:guid}")]
    [HasPermission(PermissionResources.RequestTemplates, PermissionActions.Delete)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    public async Task<IActionResult> Delete(Guid templateId, CancellationToken cancellationToken)
    {
        await templates.DeleteAsync(templateId, cancellationToken);
        return NoContent();
    }
}
