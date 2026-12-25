using Chantier.Core.Cash;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Cash;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>Catégories de dépense, communes à tous les chantiers.</summary>
[ApiController]
[Route("api/v1/cash-categories")]
[Produces("application/json")]
public sealed class CashCategoriesController(ICashQueryService queries, ICashCategoryService categories) : ControllerBase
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

    /// <summary>Ajouter une catégorie (à la suite des autres). 422 <c>CATEGORIE_EXISTANTE</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.CashCategories, PermissionActions.Update)]
    [ProducesResponseType<CashCategoryResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashCategoryResponse>> Create([FromBody] CreateCashCategoryRequest request, CancellationToken cancellationToken)
    {
        var created = await categories.CreateAsync(request.ToDto(), cancellationToken);
        return Created($"/api/v1/cash-categories/{created.Id}", created);
    }

    /// <summary>
    /// Modifier une catégorie : noms, personne ou remarque obligatoires, rang. Les dépenses déjà saisies gardent leur catégorie.
    /// 409 <c>CONFLIT_VERSION</c>, 422 <c>CATEGORIE_EXISTANTE</c> ou <c>CATEGORIE_SYSTEME</c> (« Avance ouvrier » exige toujours une personne).
    /// </summary>
    [HttpPut("{categoryId:guid}")]
    [HasPermission(PermissionResources.CashCategories, PermissionActions.Update)]
    [ProducesResponseType<CashCategoryResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashCategoryResponse>> Update(
        Guid categoryId, [FromBody] UpdateCashCategoryRequest request, CancellationToken cancellationToken)
        => Ok(await categories.UpdateAsync(categoryId, request.ToDto(), cancellationToken));

    /// <summary>
    /// « Supprimer » une catégorie : elle n'est plus proposée à la saisie, les dépenses déjà saisies la gardent (jamais de suppression réelle).
    /// 422 <c>CATEGORIE_SYSTEME</c> pour « Avance ouvrier ». Idempotent.
    /// </summary>
    [HttpPost("{categoryId:guid}/deactivate")]
    [HasPermission(PermissionResources.CashCategories, PermissionActions.Update)]
    [ProducesResponseType<CashCategoryResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashCategoryResponse>> Deactivate(Guid categoryId, CancellationToken cancellationToken)
        => Ok(await categories.SetActiveAsync(categoryId, active: false, cancellationToken));

    /// <summary>Remettre une catégorie désactivée à la saisie. Idempotent.</summary>
    [HttpPost("{categoryId:guid}/activate")]
    [HasPermission(PermissionResources.CashCategories, PermissionActions.Update)]
    [ProducesResponseType<CashCategoryResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<CashCategoryResponse>> Activate(Guid categoryId, CancellationToken cancellationToken)
        => Ok(await categories.SetActiveAsync(categoryId, active: true, cancellationToken));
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
