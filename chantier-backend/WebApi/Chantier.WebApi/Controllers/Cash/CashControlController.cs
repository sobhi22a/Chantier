using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Cash;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>
/// Contrôle des dépenses par la direction (ou un rôle délégué). Jamais sur sa propre caisse (422 <c>AUTO_CONTROLE_INTERDIT</c>) ; un rejet remet le
/// montant dans le solde du chef. Chaque action écrit la dépense, son historique et les totaux de la caisse ensemble ou pas du tout.
/// </summary>
[ApiController]
[Route("api/v1")]
[Produces("application/json")]
public sealed class CashControlController(ICashControlService control) : ControllerBase
{
    /// <summary>
    /// Dépenses de toutes les caisses visibles, hors les miennes : par défaut celles à contrôler (<c>Submitted</c>), les plus anciennes d'abord.
    /// </summary>
    /// <param name="status"><c>Submitted</c> (défaut), <c>NeedsInfo</c>, <c>Approved</c>, <c>Rejected</c> ou <c>Cancelled</c>.</param>
    /// <param name="holderUserId">Dépenses d'un chef.</param>
    /// <param name="siteId">Dépenses d'un chantier.</param>
    /// <param name="categoryId">Dépenses d'une catégorie.</param>
    /// <param name="from">Date de dépense à partir de.</param>
    /// <param name="to">Date de dépense jusqu'à.</param>
    /// <param name="sort"><c>date</c> (défaut), <c>-date</c> ou <c>-amount</c>.</param>
    /// <param name="page">Numéro de page, à partir de 1.</param>
    /// <param name="pageSize">Taille de page (1 à 200).</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("cash-expenses")]
    [HasPermission(PermissionResources.CashExpenses, PermissionActions.Control)]
    [ProducesResponseType<PagedResult<CashExpenseResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<PagedResult<CashExpenseResponse>>> List(
        [FromQuery] string? status,
        [FromQuery] Guid? holderUserId,
        [FromQuery] Guid? siteId,
        [FromQuery] Guid? categoryId,
        [FromQuery] DateOnly? from,
        [FromQuery] DateOnly? to,
        [FromQuery] string? sort = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = PagingRules.DefaultPageSize,
        CancellationToken cancellationToken = default)
        => Ok(await control.ListAsync(new CashControlQuery(status, holderUserId, siteId, categoryId, from, to, page, pageSize, sort), cancellationToken));

    /// <summary>
    /// Approuver 1 à 50 dépenses. Une transaction par dépense : <c>applied</c>, <c>duplicate</c> (déjà approuvée) ou <c>rejected</c> avec son code
    /// (version périmée, caisse propre, dépense corrigée...), sans empêcher les autres.
    /// </summary>
    [HttpPost("cash-expenses/approve")]
    [HasPermission(PermissionResources.CashExpenses, PermissionActions.Control)]
    [ProducesResponseType<CashBatchResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<CashBatchResponse>> ApproveBatch([FromBody] ApproveCashExpensesRequest request, CancellationToken cancellationToken)
        => Ok(await control.ApproveBatchAsync(request.ToItems(), cancellationToken: cancellationToken));

    /// <summary>Approuver une dépense Saisie ou À compléter. Déjà approuvée : 200 sans effet. 409 <c>CONFLIT_VERSION</c> si elle a été corrigée.</summary>
    [HttpPost("cash-boxes/{boxId:guid}/expenses/{expenseId:guid}/approve")]
    [HasPermission(PermissionResources.CashExpenses, PermissionActions.Control)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> Approve(
        Guid boxId, Guid expenseId, [FromBody] ApproveCashExpenseBody request, CancellationToken cancellationToken)
        => Ok(await control.ApproveAsync(boxId, expenseId, request.Version, cancellationToken: cancellationToken));

    /// <summary>« Demander un complément » : Saisie → À compléter, avec une remarque obligatoire pour le chef (<c>reasonNote</c>).</summary>
    [HttpPost("cash-boxes/{boxId:guid}/expenses/{expenseId:guid}/request-info")]
    [HasPermission(PermissionResources.CashExpenses, PermissionActions.Control)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> RequestInfo(
        Guid boxId, Guid expenseId, [FromBody] ReviewCashExpenseBody request, CancellationToken cancellationToken)
        => Ok(await control.RequestInfoAsync(boxId, expenseId, request.ToDto(), cancellationToken: cancellationToken));

    /// <summary>Rejeter une dépense Saisie ou À compléter, avec un motif de la liste <c>expenseRejection</c> : le montant revient au solde du chef.</summary>
    [HttpPost("cash-boxes/{boxId:guid}/expenses/{expenseId:guid}/reject")]
    [HasPermission(PermissionResources.CashExpenses, PermissionActions.Control)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> Reject(
        Guid boxId, Guid expenseId, [FromBody] ReviewCashExpenseBody request, CancellationToken cancellationToken)
        => Ok(await control.RejectAsync(boxId, expenseId, request.ToDto(), cancellationToken: cancellationToken));

    /// <summary>Annuler un contrôle (erreur de la direction) : Approuvée ou Rejetée → Saisie, avec une remarque obligatoire. Le contrôle reste dans l'historique.</summary>
    [HttpPost("cash-boxes/{boxId:guid}/expenses/{expenseId:guid}/undo-review")]
    [HasPermission(PermissionResources.CashExpenses, PermissionActions.Control)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> UndoReview(
        Guid boxId, Guid expenseId, [FromBody] ReviewCashExpenseBody request, CancellationToken cancellationToken)
        => Ok(await control.UndoReviewAsync(boxId, expenseId, request.ToDto(), cancellationToken: cancellationToken));
}
