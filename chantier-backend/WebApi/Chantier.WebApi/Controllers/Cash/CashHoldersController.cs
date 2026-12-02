using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>Vue d'ensemble de la direction : les caisses par chef.</summary>
[ApiController]
[Route("api/v1/cash-holders")]
[Produces("application/json")]
public sealed class CashHoldersController(ICashQueryService queries) : ControllerBase
{
    /// <summary>
    /// Une ligne par chef avec ses totaux (soldes négatifs compris) et le détail par caisse ; total général sur tout le filtre. Demande
    /// <c>CashBoxes.ViewAll</c> ou <c>CashExpenses.Control</c> ; seules les caisses visibles comptent. Les dépenses saisies sans réseau apparaissent à
    /// leur arrivée.
    /// </summary>
    /// <param name="siteId">Caisses d'un chantier.</param>
    /// <param name="includeClosed">Ajouter les caisses clôturées.</param>
    /// <param name="sort"><c>holderName</c> (défaut) ou <c>-balance</c>.</param>
    /// <param name="page">Numéro de page, à partir de 1.</param>
    /// <param name="pageSize">Taille de page (1 à 200).</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashHoldersResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<CashHoldersResponse>> List(
        [FromQuery] Guid? siteId,
        [FromQuery] bool includeClosed = false,
        [FromQuery] string? sort = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = PagingRules.DefaultPageSize,
        CancellationToken cancellationToken = default)
        => Ok(await queries.HoldersAsync(new CashHoldersQuery(siteId, includeClosed, page, pageSize, sort), cancellationToken));
}
