using System.Text.Json.Serialization;
using Chantier.Core.Paging;

namespace Chantier.Core.Identity;

/// <summary>Filtres de la liste des comptes (back-office : pagination par page avec total).</summary>
public sealed record UserListQuery(string? Search, string? Role, bool? IsActive, string? Sort, int Page, int PageSize);

public sealed record CreateUserDto(string? UserName, string? FullName, string? Role, string? Language, string? Phone);

public sealed record UpdateUserDto(string Version, string? FullName, string? Role, string? Language, string? Phone);

/// <summary>
/// Compte vu par l'administration. <c>phone</c> est <b>absent</b> (clé non écrite) sans la permission <c>UserPhone.View</c> (H-17).
/// </summary>
/// <param name="Phone">Téléphone du compte ; donnée personnelle.</param>
public sealed record UserResponse(
    Guid Id,
    string UserName,
    string FullName,
    string Role,
    string Language,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] string? Phone,
    bool IsActive,
    DateTimeOffset? DeactivatedAt,
    bool MustChangePassword,
    string Version,
    DateTimeOffset? CreatedAt,
    string? CreatedByName,
    DateTimeOffset? UpdatedAt,
    string? UpdatedByName);

/// <summary>Compte avec son mot de passe provisoire : montré <b>une seule fois</b>, jamais relu ni journalisé.</summary>
public sealed record UserCredentialsResponse(UserResponse User, string TemporaryPassword);

public interface IUserAdminService
{
    Task<PagedResult<UserResponse>> ListAsync(UserListQuery query, CancellationToken cancellationToken = default);

    Task<UserResponse> GetAsync(Guid userId, CancellationToken cancellationToken = default);

    /// <summary><c>IDENTIFIANT_EXISTANT</c> si l'identifiant est pris. Le mot de passe provisoire est généré par le serveur.</summary>
    Task<UserCredentialsResponse> CreateAsync(CreateUserDto dto, CancellationToken cancellationToken = default);

    /// <summary><c>DERNIER_ADMINISTRATEUR</c> si le dernier Admin actif perdrait son rôle.</summary>
    Task<UserResponse> UpdateAsync(Guid userId, UpdateUserDto dto, CancellationToken cancellationToken = default);

    /// <summary>Désactive ou réactive (jamais de suppression) ; idempotent.</summary>
    Task<UserResponse> SetActiveAsync(Guid userId, bool active, CancellationToken cancellationToken = default);

    Task<UserCredentialsResponse> ResetPasswordAsync(Guid userId, CancellationToken cancellationToken = default);
}

public sealed record CreateRoleDto(string? Name, string? Description, IReadOnlyList<string>? Permissions);

public sealed record UpdateRoleDto(string Version, string? Description, IReadOnlyList<string>? Permissions);

/// <summary>Rôle et ses permissions.</summary>
/// <param name="IsSystem">Rôle fixe fourni par l'application.</param>
/// <param name="IsLocked">Droits non modifiables (administrateur).</param>
/// <param name="UserCount">Nombre de comptes qui ont ce rôle.</param>
public sealed record RoleResponse(
    Guid Id,
    string Name,
    string? Description,
    bool IsSystem,
    bool IsLocked,
    int UserCount,
    IReadOnlyList<string> Permissions,
    string Version);

/// <summary>Permission connue de l'application.</summary>
/// <param name="ReservedToDirection">Réservée au rôle Direction (et Admin) : ne peut être donnée à aucun autre rôle.</param>
/// <param name="ReservedToAdmin">Réservée au rôle Admin : ne peut être donnée à aucun autre.</param>
public sealed record PermissionResponse(string Code, string Resource, string Action, bool ReservedToAdmin, bool ReservedToDirection);

public interface IRoleAdminService
{
    Task<IReadOnlyList<RoleResponse>> ListAsync(CancellationToken cancellationToken = default);

    IReadOnlyList<PermissionResponse> GetPermissions();

    /// <summary><c>ROLE_EXISTANT</c> si le nom est pris.</summary>
    Task<RoleResponse> CreateAsync(CreateRoleDto dto, CancellationToken cancellationToken = default);

    /// <summary>Description et permissions (le nom ne change pas) ; <c>ROLE_VERROUILLE</c> pour l'administrateur.</summary>
    Task<RoleResponse> UpdateAsync(Guid roleId, UpdateRoleDto dto, CancellationToken cancellationToken = default);
}
