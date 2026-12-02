using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Identity;
using Chantier.WebApi.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>
/// Avances données aux ouvriers et sous-traitants avec l'argent des caisses, par personne et par chantier. Elles aident à saisir à la main la retenue sur
/// la fiche de paie ; rien n'est retenu automatiquement.
/// </summary>
[ApiController]
[Route("api/v1")]
[Produces("application/json")]
public sealed class CashAdvancesController(ICashAdvanceService advances) : ControllerBase
{
    /// <summary>
    /// Avances du mois (par date de dépense) : saisies, à compléter et approuvées dans <c>total</c>, rejetées dans <c>rejectedTotal</c>, annulées exclues.
    /// <c>CashBoxes.ViewAll</c> : toutes les caisses visibles ; un titulaire : les siennes ; sinon 403.
    /// </summary>
    /// <param name="month">Mois <c>AAAA-MM</c>, obligatoire.</param>
    /// <param name="siteId">Un chantier.</param>
    /// <param name="holderUserId">Les caisses d'un chef.</param>
    /// <param name="tierId">Une personne.</param>
    /// <param name="q">Recherche dans le nom.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("cash-advances")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashAdvancesResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    public async Task<ActionResult<CashAdvancesResponse>> ForCash(
        [FromQuery] string? month,
        [FromQuery] Guid? siteId,
        [FromQuery] Guid? holderUserId,
        [FromQuery] Guid? tierId,
        [FromQuery] string? q,
        CancellationToken cancellationToken)
        => Ok(await advances.ForCashAsync(new CashAdvancesQuery(month, siteId, holderUserId, tierId, q), cancellationToken));

    /// <summary>Mêmes avances, toutes caisses confondues, pour la paie (<c>Payroll.View</c>). Aucune autre information de la caisse n'est donnée.</summary>
    /// <param name="month">Mois <c>AAAA-MM</c>, obligatoire.</param>
    /// <param name="siteId">Un chantier.</param>
    /// <param name="holderUserId">Les caisses d'un chef.</param>
    /// <param name="tierId">Une personne.</param>
    /// <param name="q">Recherche dans le nom.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet("payroll/cash-advances")]
    [HasPermission(PermissionResources.Payroll, PermissionActions.View)]
    [ProducesResponseType<CashAdvancesResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<CashAdvancesResponse>> ForPayroll(
        [FromQuery] string? month,
        [FromQuery] Guid? siteId,
        [FromQuery] Guid? holderUserId,
        [FromQuery] Guid? tierId,
        [FromQuery] string? q,
        CancellationToken cancellationToken)
        => Ok(await advances.ForPayrollAsync(new CashAdvancesQuery(month, siteId, holderUserId, tierId, q), cancellationToken));
}
