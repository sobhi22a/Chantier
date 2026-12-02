using Chantier.Core.Cash;
using Chantier.Core.Identity;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Cash;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>Alimentations d'une caisse (<c>ALM-nnn</c>) : la direction remet, le chef confirme ou conteste. Tout s'écrit ensemble ou rien.</summary>
[ApiController]
[Route("api/v1/cash-boxes/{boxId:guid}/fundings")]
[Produces("application/json")]
public sealed class CashFundingsController(ICashFundingService fundings) : ControllerBase
{
    /// <summary>
    /// Alimenter la caisse : statut À confirmer, solde inchangé. Un même <c>clientId</c> renvoyé donne 200 et la même alimentation. 422
    /// <c>CAISSE_CLOTUREE</c>, <c>TITULAIRE_DESACTIVE</c> ; 400 <c>DATE_INVALIDE</c> (date future).
    /// </summary>
    [HttpPost]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Create(
        Guid boxId, [FromBody] CreateCashFundingRequest request, CancellationToken cancellationToken)
    {
        var result = await fundings.AddAsync(boxId, request.ToDto(), cancellationToken: cancellationToken);
        return result.Created ? StatusCode(StatusCodes.Status201Created, result.Result) : Ok(result.Result);
    }

    /// <summary>« J'ai reçu » (titulaire) : le montant entre dans le solde. Déjà confirmée : 200 sans effet.</summary>
    [HttpPost("{fundingId:guid}/confirm")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Confirm(Guid boxId, Guid fundingId, CancellationToken cancellationToken)
        => Ok(await fundings.ConfirmAsync(boxId, fundingId, cancellationToken: cancellationToken));

    /// <summary>Contester (titulaire), avec un motif ; depuis À confirmer seulement. Solde inchangé. Déjà contestée : 200 sans effet.</summary>
    [HttpPost("{fundingId:guid}/dispute")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Dispute(
        Guid boxId, Guid fundingId, [FromBody] DisputeCashFundingBody request, CancellationToken cancellationToken)
        => Ok(await fundings.DisputeAsync(boxId, fundingId, request.ToDto(), cancellationToken: cancellationToken));

    /// <summary>
    /// Annuler (direction), avec un motif, une alimentation À confirmer ou Contestée. Confirmée : 422 <c>TRANSITION_INTERDITE</c>. Déjà annulée : 200
    /// sans effet.
    /// </summary>
    [HttpPost("{fundingId:guid}/cancel")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Manage)]
    [ProducesResponseType<CashTransferResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashTransferResult>> Cancel(
        Guid boxId, Guid fundingId, [FromBody] CancelCashFundingBody request, CancellationToken cancellationToken)
        => Ok(await fundings.CancelAsync(boxId, fundingId, request.ReasonNote, cancellationToken: cancellationToken));
}
