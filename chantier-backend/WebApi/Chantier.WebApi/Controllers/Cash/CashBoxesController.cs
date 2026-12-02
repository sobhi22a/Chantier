using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Cash;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>
/// Caisses des chefs de chantier : une caisse par chef et par chantier. Hors <c>/sites/{siteId}</c> (la direction voit des chantiers où elle n'est
/// pas affectée) : une caisse que l'utilisateur ne peut pas voir répond 404, comme une caisse inexistante.
/// </summary>
[ApiController]
[Route("api/v1/cash-boxes")]
[Produces("application/json")]
public sealed class CashBoxesController(ICashQueryService queries, ICashBoxService boxes) : ControllerBase
{
    /// <summary>Mes caisses (celles dont je suis titulaire sur un chantier affecté) et le total des caisses ouvertes.</summary>
    /// <param name="includeClosed">Ajouter les caisses clôturées.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("mine")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashMineResponse>(StatusCodes.Status200OK)]
    public async Task<ActionResult<CashMineResponse>> Mine([FromQuery] bool includeClosed = false, CancellationToken cancellationToken = default)
        => Ok(await queries.MineAsync(includeClosed, cancellationToken));

    /// <summary>Chefs et chantiers des caisses visibles, pour les filtres. Demande <c>CashBoxes.ViewAll</c> ou <c>CashExpenses.Control</c>.</summary>
    [HttpGet("filters")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashFiltersResponse>(StatusCodes.Status200OK)]
    public async Task<ActionResult<CashFiltersResponse>> Filters(CancellationToken cancellationToken)
        => Ok(await queries.FiltersAsync(cancellationToken));

    /// <summary>Chefs de chantier actifs à qui une caisse peut être ouverte, avec leurs chantiers sans caisse ouverte.</summary>
    [HttpGet("eligible-holders")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashEligibleHoldersResponse>(StatusCodes.Status200OK)]
    public async Task<ActionResult<CashEligibleHoldersResponse>> EligibleHolders(CancellationToken cancellationToken)
        => Ok(await queries.EligibleHoldersAsync(cancellationToken));

    /// <summary>
    /// Ouvrir une caisse avec sa première alimentation (à confirmer, solde 0,00). Numéros <c>CAI-nnn</c> et <c>ALM-nnn</c> du chantier. 403 <c>INTERDIT</c>
    /// si l'ouverture est fermée sur ce serveur (<c>openingEnabled</c> de <c>GET /settings/cash</c>). 422 <c>CAISSE_DEJA_OUVERTE</c>,
    /// <c>CHEF_NON_AFFECTE</c>, <c>CHANTIER_ARCHIVE</c>. Un même <c>clientId</c> renvoyé donne 200 et la même caisse.
    /// </summary>
    [HttpPost]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashBoxDetailResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<CashBoxDetailResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashBoxDetailResponse>> Open([FromBody] OpenCashBoxRequest request, CancellationToken cancellationToken)
    {
        var result = await boxes.OpenAsync(request.ToDto(), cancellationToken: cancellationToken);
        return result.Created
            ? CreatedAtAction(nameof(Get), new { boxId = result.Detail.CashBox.Id }, result.Detail)
            : Ok(result.Detail);
    }

    /// <summary>Fiche d'une caisse : soldes, marques, remises à confirmer ou contestées, dépenses à compléter et rejetées.</summary>
    [HttpGet("{boxId:guid}")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashBoxDetailResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<CashBoxDetailResponse>> Get(Guid boxId, CancellationToken cancellationToken)
        => Ok(await queries.DetailAsync(boxId, cancellationToken));

    /// <summary>
    /// Journal d'une caisse, les lignes les plus récentes d'abord (date d'opération puis ordre d'arrivée). Le solde après chaque ligne est calculé sur le
    /// journal complet, avant les filtres.
    /// </summary>
    /// <param name="boxId">Caisse.</param>
    /// <param name="month">Mois (<c>AAAA-MM</c>).</param>
    /// <param name="from">Date d'opération à partir de (incluse).</param>
    /// <param name="to">Date d'opération jusqu'à (incluse).</param>
    /// <param name="kind"><c>Funding</c>, <c>Return</c> ou <c>Expense</c>.</param>
    /// <param name="categoryId">Dépenses d'une catégorie.</param>
    /// <param name="status">Statut d'un transfert ou d'une dépense (<c>Submitted</c>, <c>Confirmed</c>, <c>Cancelled</c>...).</param>
    /// <param name="noProof"><c>true</c> : seulement les dépenses sans reçu (motif et aucune photo reçue).</param>
    /// <param name="page">Numéro de page, à partir de 1.</param>
    /// <param name="pageSize">Taille de page (1 à 200).</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("{boxId:guid}/ledger")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<PagedResult<CashLedgerLine>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<PagedResult<CashLedgerLine>>> Ledger(
        Guid boxId,
        [FromQuery] string? month,
        [FromQuery] DateOnly? from,
        [FromQuery] DateOnly? to,
        [FromQuery] CashLedgerKind? kind,
        [FromQuery] Guid? categoryId,
        [FromQuery] string? status,
        [FromQuery] bool? noProof,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = PagingRules.DefaultPageSize,
        CancellationToken cancellationToken = default)
        => Ok(await queries.LedgerAsync(
            boxId, new CashLedgerQuery(page, pageSize, month, from, to, kind, categoryId, status, noProof), cancellationToken));

    /// <summary>
    /// Clôturer une caisse (direction) : solde nul, aucune remise à confirmer ou contestée, aucune dépense à contrôler ; elle passe en lecture seule.
    /// 422 <c>CLOTURE_IMPOSSIBLE</c> avec <c>errors</c> (<c>balance</c>, <c>pendingTransfers</c>, <c>expensesToControl</c>). Déjà clôturée : 200 sans effet.
    /// </summary>
    [HttpPost("{boxId:guid}/close")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashBoxResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashBoxResponse>> Close(Guid boxId, CancellationToken cancellationToken)
        => Ok(await boxes.CloseAsync(boxId, cancellationToken: cancellationToken));

    /// <summary>Régler ou retirer le seuil « solde bas ». 409 <c>CONFLIT_VERSION</c> si la caisse a changé ; 422 <c>CAISSE_CLOTUREE</c>.</summary>
    [HttpPut("{boxId:guid}/threshold")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashBoxResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashBoxResponse>> SetThreshold(
        Guid boxId, [FromBody] UpdateCashThresholdRequest request, CancellationToken cancellationToken)
        => Ok(await boxes.SetThresholdAsync(boxId, request.Version, request.LowBalanceThreshold, cancellationToken: cancellationToken));
}
