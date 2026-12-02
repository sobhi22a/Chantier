using Chantier.Core.Cash;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>Catégories de dépense, communes à tous les chantiers.</summary>
[ApiController]
[Route("api/v1/cash-categories")]
[Produces("application/json")]
public sealed class CashCategoriesController(ICashQueryService queries) : ControllerBase
{
    /// <summary>Liste des catégories, dans l'ordre d'affichage.</summary>
    /// <param name="includeInactive">Ajouter les catégories désactivées.</param>
    /// <param name="cancellationToken">Annulation.</param>
    [HttpGet]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<CashCategoryResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ItemsResponse<CashCategoryResponse>>> List(
        [FromQuery] bool includeInactive = false, CancellationToken cancellationToken = default)
        => Ok(await queries.CategoriesAsync(includeInactive, cancellationToken));
}

/// <summary>Réglages et listes de motifs de la caisse.</summary>
[ApiController]
[Route("api/v1/settings/cash")]
[Produces("application/json")]
public sealed class CashSettingsController(IOptions<CashOptions> options, IOptions<PhotoStorageOptions> storage) : ControllerBase
{
    /// <summary>Ouverture permise, limites de saisie et listes de motifs ; aucun montant de caisse.</summary>
    [HttpGet]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [ProducesResponseType<CashSettingsResponse>(StatusCodes.Status200OK)]
    public ActionResult<CashSettingsResponse> Get() => Ok(CashSettingsResponse.From(options.Value, storage.Value.MaxPhotoBytes));
}
