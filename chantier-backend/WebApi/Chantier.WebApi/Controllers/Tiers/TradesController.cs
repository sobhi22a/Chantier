using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Tiers;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Tiers;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Tiers;

/// <summary>Métiers (tâches) attribuables aux personnes, <b>communs à tous les chantiers</b>.</summary>
[ApiController]
[Route("api/v1/trades")]
[Produces("application/json")]
public sealed class TradesController(ITradeService trades) : ControllerBase
{
    /// <summary>Métiers triés par nom.</summary>
    /// <param name="includeInactive">Inclure les métiers désactivés.</param>
    [HttpGet]
    [HasPermission(PermissionResources.Trades, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<TradeResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ItemsResponse<TradeResponse>>> List(
        [FromQuery] bool includeInactive = false,
        CancellationToken cancellationToken = default)
        => Ok(new ItemsResponse<TradeResponse>(await trades.ListAsync(includeInactive, cancellationToken)));

    /// <summary>Créer un métier. 422 <c>METIER_EXISTANT</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.Trades, PermissionActions.Create)]
    [ProducesResponseType<TradeResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<TradeResponse>> Create([FromBody] CreateTradeRequest request, CancellationToken cancellationToken)
    {
        var created = await trades.CreateAsync(request.ToDto(), cancellationToken);
        return Created($"/api/v1/trades/{created.Id}", created);
    }

    /// <summary>Renommer un métier.</summary>
    [HttpPut("{tradeId:guid}")]
    [HasPermission(PermissionResources.Trades, PermissionActions.Update)]
    [ProducesResponseType<TradeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<TradeResponse>> Update(Guid tradeId, [FromBody] UpdateTradeRequest request, CancellationToken cancellationToken)
        => Ok(await trades.UpdateAsync(tradeId, request.ToDto(), cancellationToken));

    /// <summary>Désactiver un métier : il reste sur les personnes qui l'ont mais n'est plus proposé. Idempotent.</summary>
    [HttpPost("{tradeId:guid}/deactivate")]
    [HasPermission(PermissionResources.Trades, PermissionActions.Update)]
    [ProducesResponseType<TradeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<TradeResponse>> Deactivate(Guid tradeId, CancellationToken cancellationToken)
        => Ok(await trades.SetActiveAsync(tradeId, active: false, cancellationToken));

    /// <summary>Réactiver un métier. Idempotent.</summary>
    [HttpPost("{tradeId:guid}/activate")]
    [HasPermission(PermissionResources.Trades, PermissionActions.Update)]
    [ProducesResponseType<TradeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<TradeResponse>> Activate(Guid tradeId, CancellationToken cancellationToken)
        => Ok(await trades.SetActiveAsync(tradeId, active: true, cancellationToken));
}
