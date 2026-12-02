using Chantier.Core.Cash;
using Chantier.Core.Identity;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Cash;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>
/// Dépenses d'une caisse (<c>DEC-nnn</c>). Seul le titulaire saisit, corrige et annule ; la dépense, son numéro, son historique et les totaux de la
/// caisse s'écrivent ensemble ou pas du tout.
/// </summary>
[ApiController]
[Route("api/v1/cash-boxes/{boxId:guid}/expenses")]
[Produces("application/json")]
public sealed class CashExpensesController(ICashExpenseService expenses) : ControllerBase
{
    /// <summary>Une dépense avec ses photos et son historique.</summary>
    [HttpGet("{expenseId:guid}")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashExpenseDetailResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<CashExpenseDetailResponse>> Get(Guid boxId, Guid expenseId, CancellationToken cancellationToken)
        => Ok(await expenses.GetAsync(boxId, expenseId, cancellationToken));

    /// <summary>
    /// Saisir une dépense. Un solde insuffisant n'est jamais un refus (marque <c>Overdraft</c>). Un même <c>clientId</c> renvoyé donne 200 et la même
    /// dépense. 422 <c>JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE</c>, <c>OUVRIER_NON_AFFECTE</c>, <c>CAISSE_CLOTUREE</c> ; 400 <c>DATE_INVALIDE</c>.
    /// </summary>
    [HttpPost]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> Create(
        Guid boxId, [FromBody] CreateCashExpenseRequest request, CancellationToken cancellationToken)
    {
        var result = await expenses.CreateAsync(boxId, request.ToDto(), cancellationToken: cancellationToken);
        return result.Created
            ? CreatedAtAction(nameof(Get), new { boxId, expenseId = result.Result.Expense.Id }, result.Result)
            : Ok(result.Result);
    }

    /// <summary>
    /// Corriger une dépense Saisie ou À compléter (remplacement complet, numéro et caisse inchangés, anciennes valeurs gardées dans l'historique). 409
    /// <c>CONFLIT_VERSION</c> avec la dépense actuelle dans <c>current</c> ; 422 <c>TRANSITION_INTERDITE</c>.
    /// </summary>
    [HttpPut("{expenseId:guid}")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> Update(
        Guid boxId, Guid expenseId, [FromBody] UpdateCashExpenseRequest request, CancellationToken cancellationToken)
        => Ok(await expenses.UpdateAsync(boxId, expenseId, request.ToDto(), cancellationToken: cancellationToken));

    /// <summary>
    /// « Mettre sur une autre caisse » : la dépense (encore Saisie ou À compléter) est annulée avec le motif « mauvaise caisse » et recréée sur l'autre
    /// caisse ouverte du même chef, avec un nouveau numéro et ses photos, en une seule transaction. La réponse donne la nouvelle dépense et les deux caisses.
    /// Un même <c>newClientId</c> renvoyé donne 200. 422 <c>OUVRIER_NON_AFFECTE</c>, <c>CAISSE_CLOTUREE</c>, <c>TRANSITION_INTERDITE</c>.
    /// </summary>
    [HttpPost("{expenseId:guid}/move")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> Move(
        Guid boxId, Guid expenseId, [FromBody] MoveCashExpenseRequest request, CancellationToken cancellationToken)
    {
        var result = await expenses.MoveAsync(boxId, expenseId, request.ToDto(), cancellationToken: cancellationToken);
        return result.Created ? StatusCode(StatusCodes.Status201Created, result.Result) : Ok(result.Result);
    }

    /// <summary>« Renvoyer » : le chef répond à une demande de complément (À compléter → Saisie). Déjà renvoyée : 200 sans effet.</summary>
    [HttpPost("{expenseId:guid}/resubmit")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> Resubmit(
        Guid boxId, Guid expenseId, [FromBody] ResubmitCashExpenseBody request, CancellationToken cancellationToken)
        => Ok(await expenses.ResubmitAsync(boxId, expenseId, request.Reply, cancellationToken: cancellationToken));

    /// <summary>Annuler une dépense Saisie ou À compléter, avec un motif : hors de tous les totaux, numéro non réutilisé. Déjà annulée : 200 sans effet.</summary>
    [HttpPost("{expenseId:guid}/cancel")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashExpenseResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashExpenseResult>> Cancel(
        Guid boxId, Guid expenseId, [FromBody] CancelCashExpenseBody request, CancellationToken cancellationToken)
        => Ok(await expenses.CancelAsync(boxId, expenseId, request.ToDto(), cancellationToken: cancellationToken));
}
