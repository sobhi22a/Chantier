using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Administration;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Administration;

/// <summary>Rôles et permissions (Admin). Les droits de l'administrateur sont verrouillés ; aucun rôle n'est supprimé.</summary>
[ApiController]
[Route("api/v1/roles")]
[Produces("application/json")]
public sealed class RolesController(IRoleAdminService roles) : ControllerBase
{
    /// <summary>Tous les rôles avec leurs permissions et leur nombre de comptes.</summary>
    [HttpGet]
    [HasPermission(PermissionResources.Roles, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<RoleResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ItemsResponse<RoleResponse>>> List(CancellationToken cancellationToken)
        => Ok(new ItemsResponse<RoleResponse>(await roles.ListAsync(cancellationToken)));

    /// <summary>Catalogue des permissions connues de l'application.</summary>
    [HttpGet("permissions")]
    [HasPermission(PermissionResources.Roles, PermissionActions.View)]
    [ProducesResponseType<ItemsResponse<PermissionResponse>>(StatusCodes.Status200OK)]
    public ActionResult<ItemsResponse<PermissionResponse>> Permissions()
        => Ok(new ItemsResponse<PermissionResponse>(roles.GetPermissions()));

    /// <summary>Créer un rôle. 422 <c>ROLE_EXISTANT</c>.</summary>
    [HttpPost]
    [HasPermission(PermissionResources.Roles, PermissionActions.Create)]
    [ProducesResponseType<RoleResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RoleResponse>> Create([FromBody] CreateRoleRequest request, CancellationToken cancellationToken)
    {
        var created = await roles.CreateAsync(request.ToDto(), cancellationToken);
        return Created($"/api/v1/roles/{created.Id}", created);
    }

    /// <summary>Modifier la description et les permissions d'un rôle. 422 <c>ROLE_VERROUILLE</c>.</summary>
    [HttpPut("{roleId:guid}")]
    [HasPermission(PermissionResources.Roles, PermissionActions.Update)]
    [ProducesResponseType<RoleResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<RoleResponse>> Update(Guid roleId, [FromBody] UpdateRoleRequest request, CancellationToken cancellationToken)
        => Ok(await roles.UpdateAsync(roleId, request.ToDto(), cancellationToken));
}
