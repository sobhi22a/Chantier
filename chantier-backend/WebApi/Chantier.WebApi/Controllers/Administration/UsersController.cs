using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Administration;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Administration;

/// <summary>Comptes utilisateurs (Admin). Un compte n'est jamais supprimé : il est désactivé.</summary>
[ApiController]
[Route("api/v1/users")]
[Produces("application/json")]
public sealed class UsersController(IUserAdminService users) : ControllerBase
{
    /// <summary>Comptes, avec recherche, filtres et pagination avec total.</summary>
    /// <param name="q">Recherche dans le nom complet et l'identifiant.</param>
    /// <param name="roleName">Limiter à un rôle.</param>
    /// <param name="isActive">Limiter aux comptes actifs (<c>true</c>) ou désactivés (<c>false</c>).</param>
    /// <param name="sort"><c>fullName</c> (défaut), <c>-fullName</c>, <c>userName</c>, <c>-userName</c>, <c>createdAt</c>, <c>-createdAt</c>.</param>
    /// <param name="page">Numéro de page, à partir de 1.</param>
    /// <param name="pageSize">Taille de page (1 à 200).</param>
    [HttpGet]
    [HasPermission(PermissionResources.Users, PermissionActions.View)]
    [ProducesResponseType<PagedResult<UserResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    public async Task<ActionResult<PagedResult<UserResponse>>> List(
        [FromQuery] string? q,
        [FromQuery] string? roleName,
        [FromQuery] bool? isActive,
        [FromQuery] string? sort = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = PagingRules.DefaultPageSize,
        CancellationToken cancellationToken = default)
        => Ok(await users.ListAsync(new UserListQuery(q, roleName, isActive, sort, page, pageSize), cancellationToken));

    /// <summary>Un compte.</summary>
    [HttpGet("{userId:guid}")]
    [HasPermission(PermissionResources.Users, PermissionActions.View)]
    [ProducesResponseType<UserResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<UserResponse>> Get(Guid userId, CancellationToken cancellationToken)
        => Ok(await users.GetAsync(userId, cancellationToken));

    /// <summary>Créer un compte. Le mot de passe provisoire n'est montré qu'ici. 422 <c>IDENTIFIANT_EXISTANT</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.Users, PermissionActions.Create)]
    [ProducesResponseType<UserCredentialsResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<UserCredentialsResponse>> Create([FromBody] CreateUserRequest request, CancellationToken cancellationToken)
    {
        var created = await users.CreateAsync(request.ToDto(), cancellationToken);
        return CreatedAtAction(nameof(Get), new { userId = created.User.Id }, created);
    }

    /// <summary>Modifier un compte et son rôle. 422 <c>DERNIER_ADMINISTRATEUR</c>.</summary>
    [HttpPut("{userId:guid}")]
    [HasPermission(PermissionResources.Users, PermissionActions.Update)]
    [ProducesResponseType<UserResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<UserResponse>> Update(Guid userId, [FromBody] UpdateUserRequest request, CancellationToken cancellationToken)
        => Ok(await users.UpdateAsync(userId, request.ToDto(), cancellationToken));

    /// <summary>Désactiver : plus de connexion ni de synchronisation, l'historique reste. 422 <c>DERNIER_ADMINISTRATEUR</c>.</summary>
    [HttpPost("{userId:guid}/deactivate")]
    [HasPermission(PermissionResources.Users, PermissionActions.Update)]
    [ProducesResponseType<UserResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<UserResponse>> Deactivate(Guid userId, CancellationToken cancellationToken)
        => Ok(await users.SetActiveAsync(userId, active: false, cancellationToken));

    /// <summary>Réactiver un compte désactivé. Idempotent.</summary>
    [HttpPost("{userId:guid}/activate")]
    [HasPermission(PermissionResources.Users, PermissionActions.Update)]
    [ProducesResponseType<UserResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<UserResponse>> Activate(Guid userId, CancellationToken cancellationToken)
        => Ok(await users.SetActiveAsync(userId, active: true, cancellationToken));

    /// <summary>Générer un nouveau mot de passe provisoire : l'ancien ne marche plus et les sessions tombent.</summary>
    [HttpPost("{userId:guid}/reset-password")]
    [HasPermission(PermissionResources.Users, PermissionActions.Update)]
    [ProducesResponseType<UserCredentialsResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<UserCredentialsResponse>> ResetPassword(Guid userId, CancellationToken cancellationToken)
        => Ok(await users.ResetPasswordAsync(userId, cancellationToken));
}
