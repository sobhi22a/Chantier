using Chantier.Core.Cash;
using Chantier.Core.Identity;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Cash;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>
/// Restitutions d'une caisse (<c>RET-nnn</c>) : le chef rend de l'argent, la direction confirme. Une restitution à confirmer réduit le disponible tout de
/// suite, le solde à la confirmation. Jamais confirmée par son auteur. Tout s'écrit ensemble ou rien.
/// </summary>
[ApiController]
[Route("api/v1/cash-boxes/{boxId:guid}/returns")]
[Produces("application/json")]
public sealed class CashReturnsController(ICashReturnService returns) : ControllerBase
{
    /// <summary>
    /// Rendre de l'argent (titulaire) : statut À confirmer. Un même <c>clientId</c> renvoyé donne 200 et la même restitution. 422
    /// <c>MONTANT_SUPERIEUR_AU_DISPONIBLE</c> (disponible de cette caisse), <c>CAISSE_CLOTUREE</c> ; 400 <c>DATE_INVALIDE</c>.
    /// </summary>
    [HttpPost]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Create(
        Guid boxId, [FromBody] CreateCashReturnRequest request, CancellationToken cancellationToken)
    {
        var result = await returns.AddAsync(boxId, request.ToDto(), cancellationToken: cancellationToken);
        return result.Created ? StatusCode(StatusCodes.Status201Created, result.Result) : Ok(result.Result);
    }

    /// <summary>
    /// Constater une restitution (direction, chef absent) : créée confirmée avec <c>observedByDirection</c>, remarque obligatoire, même limite que le
    /// disponible. Jamais sur sa propre caisse.
    /// </summary>
    [HttpPost("observed")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> CreateObserved(
        Guid boxId, [FromBody] ObservedCashReturnRequest request, CancellationToken cancellationToken)
    {
        var result = await returns.AddObservedAsync(boxId, request.ToDto(), cancellationToken: cancellationToken);
        return result.Created ? StatusCode(StatusCodes.Status201Created, result.Result) : Ok(result.Result);
    }

    /// <summary>Confirmer la réception (direction) : le montant sort du solde. Jamais par l'auteur (422 <c>AUTO_CONTROLE_INTERDIT</c>). Déjà confirmée : 200 sans effet.</summary>
    [HttpPost("{returnId:guid}/confirm")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Confirm(Guid boxId, Guid returnId, CancellationToken cancellationToken)
        => Ok(await returns.ConfirmAsync(boxId, returnId, cancellationToken: cancellationToken));

    /// <summary>Contester (direction) une restitution À confirmer, avec une remarque obligatoire ; le disponible est rétabli. Déjà contestée : 200 sans effet.</summary>
    [HttpPost("{returnId:guid}/dispute")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Dispute(
        Guid boxId, Guid returnId, [FromBody] CashReturnReasonBody request, CancellationToken cancellationToken)
        => Ok(await returns.DisputeAsync(boxId, returnId, request.ReasonNote, cancellationToken: cancellationToken));

    /// <summary>
    /// Annuler, avec une remarque : le titulaire annule une restitution À confirmer ou Contestée ; la direction une restitution Contestée seulement (403
    /// sinon). Confirmée : 422 <c>TRANSITION_INTERDITE</c>. Déjà annulée : 200 sans effet.
    /// </summary>
    [HttpPost("{returnId:guid}/cancel")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Cancel(
        Guid boxId, Guid returnId, [FromBody] CashReturnReasonBody request, CancellationToken cancellationToken)
        => Ok(await returns.CancelAsync(boxId, returnId, request.ReasonNote, cancellationToken: cancellationToken));
}
