using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Identity;
using Chantier.WebApi.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>Aide à la saisie d'une dépense, sur toutes mes caisses.</summary>
[ApiController]
[Route("api/v1/cash-expenses")]
[Produces("application/json")]
public sealed class CashExpenseChecksController(ICashQueryService queries) : ControllerBase
{
    /// <summary>
    /// « Déjà saisie ? » et « Déjà donné ce mois » : dépenses non annulées de même montant, date et catégorie (et même bénéficiaire quand les deux en
    /// ont un), et total déjà donné à la personne sur le mois de <c>date</c>. Jamais bloquant ; rien n'est écrit.
    /// </summary>
    /// <param name="date">Date de la dépense (obligatoire).</param>
    /// <param name="amount">Montant ; sans lui ou sans <c>categoryId</c>, <c>duplicates</c> est vide.</param>
    /// <param name="categoryId">Catégorie.</param>
    /// <param name="tierId">Personne payée : ajoute <c>advancesThisMonth</c>.</param>
    /// <param name="beneficiaryName">Bénéficiaire saisi librement.</param>
    /// <param name="excludeExpenseId">Dépense en cours de correction, à ignorer.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("check")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashDuplicateCheckResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<CashDuplicateCheckResponse>> Check(
        [FromQuery] DateOnly? date,
        [FromQuery] decimal? amount,
        [FromQuery] Guid? categoryId,
        [FromQuery] Guid? tierId,
        [FromQuery] string? beneficiaryName,
        [FromQuery] Guid? excludeExpenseId,
        CancellationToken cancellationToken)
        => Ok(await queries.CheckAsync(new CashDuplicateQuery(date, amount, categoryId, tierId, beneficiaryName, excludeExpenseId), cancellationToken));
}
