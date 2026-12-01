using Chantier.Core.DTOs.Tiers;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Tiers;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Tiers;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Tiers;

/// <summary>Tiers : personnes travaillant sur les chantiers (ouvriers, maçons...), sans compte de connexion.</summary>
[ApiController]
[Route("api/v1/tiers")]
[Produces("application/json")]
public sealed class TiersController(ITierService tiers) : ControllerBase
{
    /// <summary>Personnes, avec recherche, filtre par métier et pagination avec total.</summary>
    /// <param name="q">Recherche dans le nom.</param>
    /// <param name="tradeId">Limiter aux personnes ayant ce métier.</param>
    /// <param name="isActive">Limiter aux personnes actives (<c>true</c>) ou désactivées (<c>false</c>).</param>
    /// <param name="sort"><c>name</c> (défaut), <c>-name</c>, <c>createdAt</c>, <c>-createdAt</c>.</param>
    /// <param name="page">Numéro de page, à partir de 1.</param>
    /// <param name="pageSize">Taille de page (1 à 200).</param>
    [HttpGet]
    [HasPermission(PermissionResources.Tiers, PermissionActions.View)]
    [ProducesResponseType<PagedResult<TierResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<PagedResult<TierResponse>>> List(
        [FromQuery] string? q,
        [FromQuery] Guid? tradeId,
        [FromQuery] bool? isActive,
        [FromQuery] string? sort = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = PagingRules.DefaultPageSize,
        CancellationToken cancellationToken = default)
        => Ok(await tiers.ListAsync(new TierListQuery(q, tradeId, isActive, sort, page, pageSize), cancellationToken));

    /// <summary>Une personne.</summary>
    [HttpGet("{tierId:guid}")]
    [HasPermission(PermissionResources.Tiers, PermissionActions.View)]
    [ProducesResponseType<TierResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<TierResponse>> Get(Guid tierId, CancellationToken cancellationToken)
        => Ok(await tiers.GetAsync(tierId, cancellationToken));

    /// <summary>Créer une personne avec ses métiers. 422 <c>METIER_INACTIF</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.Tiers, PermissionActions.Create)]
    [ProducesResponseType<TierResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<TierResponse>> Create([FromBody] CreateTierRequest request, CancellationToken cancellationToken)
    {
        var created = await tiers.CreateAsync(request.ToDto(), cancellationToken);
        return CreatedAtAction(nameof(Get), new { tierId = created.Id }, created);
    }

    /// <summary>Modifier une personne et ses métiers (liste complète).</summary>
    [HttpPut("{tierId:guid}")]
    [HasPermission(PermissionResources.Tiers, PermissionActions.Update)]
    [ProducesResponseType<TierResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<TierResponse>> Update(Guid tierId, [FromBody] UpdateTierRequest request, CancellationToken cancellationToken)
        => Ok(await tiers.UpdateAsync(tierId, request.ToDto(), cancellationToken));

    /// <summary>Désactiver une personne : elle reste dans l'historique mais n'est plus affectable. Idempotent.</summary>
    [HttpPost("{tierId:guid}/deactivate")]
    [HasPermission(PermissionResources.Tiers, PermissionActions.Update)]
    [ProducesResponseType<TierResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<TierResponse>> Deactivate(Guid tierId, CancellationToken cancellationToken)
        => Ok(await tiers.SetActiveAsync(tierId, active: false, cancellationToken));

    /// <summary>Réactiver une personne. Idempotent.</summary>
    [HttpPost("{tierId:guid}/activate")]
    [HasPermission(PermissionResources.Tiers, PermissionActions.Update)]
    [ProducesResponseType<TierResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<TierResponse>> Activate(Guid tierId, CancellationToken cancellationToken)
        => Ok(await tiers.SetActiveAsync(tierId, active: true, cancellationToken));
}
