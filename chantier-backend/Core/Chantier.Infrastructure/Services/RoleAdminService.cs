using System.Security.Claims;
using System.Text.RegularExpressions;
using Chantier.Core.Abstractions;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Chantier.Infrastructure.Services;

/// <summary>
/// Roles et permissions (calque sur la gestion des roles de Kardinal) : creation d'un role, modification de sa description et de
/// ses permissions. Les droits d'Admin sont verrouilles et les permissions reservees ne se donnent a personne d'autre : on ne peut
/// ni se bloquer dehors ni s'attribuer des droits. Aucun role n'est supprime (H-13).
/// </summary>
public sealed partial class RoleAdminService(
    RoleManager<AppRole> roles,
    ApplicationDbContext db,
    IPermissionService permissionCache,
    ICurrentUser currentUser,
    TimeProvider time,
    ILogger<RoleAdminService> logger) : IRoleAdminService
{
    [GeneratedRegex(@"^[\p{L}\p{M}\p{Nd}][\p{L}\p{M}\p{Nd} '\-]*$")]
    private static partial Regex NamePattern();

    public async Task<IReadOnlyList<RoleResponse>> ListAsync(CancellationToken cancellationToken = default)
    {
        var rows = await db.Roles.AsNoTracking().OrderBy(role => role.Name).ToListAsync(cancellationToken);
        return await ToResponsesAsync(rows, cancellationToken);
    }

    public IReadOnlyList<PermissionResponse> GetPermissions()
        => Permissions.All()
            .Select(code =>
            {
                var parts = code.Split('.', 2);
                return new PermissionResponse(
                    code, parts[0], parts[1], Permissions.ReservedToAdmin.Contains(code), Permissions.ReservedToDirection.Contains(code));
            })
            .ToList();

    public async Task<RoleResponse> CreateAsync(CreateRoleDto dto, CancellationToken cancellationToken = default)
    {
        var errors = new ErrorCollector();
        var name = dto.Name?.Trim() ?? string.Empty;
        if (name.Length is < 2 or > AppRole.NameMaxLength || !NamePattern().IsMatch(name))
        {
            errors.Add("name", $"Le nom doit contenir de 2 à {AppRole.NameMaxLength} caractères : lettres, chiffres, espaces, - et '.");
        }

        var description = CheckDescription(dto.Description, errors);
        var wanted = CheckPermissions(dto.Permissions, errors);
        CheckReservedToDirection(wanted, name, errors);
        errors.ThrowIfAny();

        AppRole role;
        try
        {
            role = await DbTransactions.RunAsync(
                db,
                async () =>
                {
                    var created = new AppRole(name)
                    {
                        Description = description,
                        CreatedAt = time.GetUtcNow(),
                        CreatedBy = currentUser.Id,
                    };
                    Ensure(await roles.CreateAsync(created));
                    foreach (var permission in wanted)
                    {
                        Ensure(await roles.AddClaimAsync(created, new Claim(Permissions.ClaimType, permission)));
                    }

                    return created;
                },
                cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }

        permissionCache.Invalidate();
        logger.LogInformation("Rôle créé {RoleId} par {ActorId}", role.Id, currentUser.Id);
        return await ToResponseAsync(role, cancellationToken);
    }

    public async Task<RoleResponse> UpdateAsync(Guid roleId, UpdateRoleDto dto, CancellationToken cancellationToken = default)
    {
        var errors = new ErrorCollector();
        var description = CheckDescription(dto.Description, errors);
        var wanted = CheckPermissions(dto.Permissions, errors);
        errors.ThrowIfAny();

        var role = await DbTransactions.RunAsync(
            db,
            async () =>
            {
                var current = await roles.FindByIdAsync(roleId.ToString()) ?? throw new NotFoundException();
                if (current.Name == RoleNames.Admin)
                {
                    throw new DomainRuleException(ErrorCodes.RoleVerrouille, "Les droits de l'administrateur ne se modifient pas.");
                }

                if (!string.Equals(current.ConcurrencyStamp, dto.Version, StringComparison.Ordinal))
                {
                    throw new ConflictException(await ToResponseAsync(current, cancellationToken));
                }

                var reserved = new ErrorCollector();
                CheckReservedToDirection(wanted, current.Name, reserved);
                reserved.ThrowIfAny();

                current.Description = description;
                current.UpdatedAt = time.GetUtcNow();
                current.UpdatedBy = currentUser.Id;
                // UpdateAsync renouvelle la version, meme si seules les permissions changent.
                Ensure(await roles.UpdateAsync(current));

                var claims = (await roles.GetClaimsAsync(current)).Where(claim => claim.Type == Permissions.ClaimType).ToList();
                foreach (var claim in claims.Where(claim => !wanted.Contains(claim.Value)))
                {
                    Ensure(await roles.RemoveClaimAsync(current, claim));
                }

                foreach (var permission in wanted.Where(permission => claims.All(claim => claim.Value != permission)))
                {
                    Ensure(await roles.AddClaimAsync(current, new Claim(Permissions.ClaimType, permission)));
                }

                return current;
            },
            cancellationToken);

        permissionCache.Invalidate();
        logger.LogInformation("Rôle modifié {RoleId} par {ActorId}", roleId, currentUser.Id);
        return await ToResponseAsync(role, cancellationToken);
    }

    private static string? CheckDescription(string? value, ErrorCollector errors)
    {
        var description = string.IsNullOrWhiteSpace(value) ? null : value.Trim();
        if (description?.Length > AppRole.DescriptionMaxLength)
        {
            errors.Add("description", $"Trop long ({AppRole.DescriptionMaxLength} caractères au maximum).");
        }

        return description;
    }

    private static List<string> CheckPermissions(IReadOnlyList<string>? values, ErrorCollector errors)
    {
        var wanted = (values ?? []).Distinct(StringComparer.Ordinal).ToList();

        // Controler les depenses sans voir les caisses n'aurait aucun sens (ADR 0024).
        if (wanted.Contains(Permissions.CashExpensesControl) && !wanted.Contains(Permissions.CashBoxesView))
        {
            wanted.Add(Permissions.CashBoxesView);
        }

        var known = Permissions.All();
        if (wanted.Any(permission => !known.Contains(permission)))
        {
            errors.Add("permissions", "Permission inconnue.");
        }
        else if (wanted.Any(Permissions.ReservedToAdmin.Contains))
        {
            errors.Add("permissions", "Une permission réservée à l'administrateur ne peut pas être donnée à un autre rôle.");
        }

        return wanted;
    }

    private static void CheckReservedToDirection(IReadOnlyList<string> wanted, string? roleName, ErrorCollector errors)
    {
        if (!string.Equals(roleName, RoleNames.Direction, StringComparison.OrdinalIgnoreCase) && wanted.Any(Permissions.ReservedToDirection.Contains))
        {
            errors.Add("permissions", "Une permission réservée à la direction ne peut pas être donnée à un autre rôle.");
        }
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.RoleExistant, "Un rôle de même nom existe déjà.");

    private static void Ensure(IdentityResult result)
    {
        if (result.Succeeded)
        {
            return;
        }

        if (result.Errors.Any(error => error.Code == nameof(IdentityErrorDescriber.DuplicateRoleName)))
        {
            throw NameTaken();
        }

        if (result.Errors.Any(error => error.Code == nameof(IdentityErrorDescriber.ConcurrencyFailure)))
        {
            throw new ConflictException();
        }

        throw new InvalidOperationException($"Opération sur le rôle refusée ({string.Join(", ", result.Errors.Select(error => error.Code))}).");
    }

    private async Task<RoleResponse> ToResponseAsync(AppRole role, CancellationToken cancellationToken)
        => (await ToResponsesAsync([role], cancellationToken))[0];

    private async Task<List<RoleResponse>> ToResponsesAsync(IReadOnlyCollection<AppRole> rows, CancellationToken cancellationToken)
    {
        var ids = rows.Select(role => role.Id).ToList();
        var claims = await db.RoleClaims.AsNoTracking()
            .Where(claim => ids.Contains(claim.RoleId) && claim.ClaimType == Permissions.ClaimType)
            .Select(claim => new { claim.RoleId, claim.ClaimValue })
            .ToListAsync(cancellationToken);
        var counts = await db.UserRoles.AsNoTracking()
            .Where(link => ids.Contains(link.RoleId))
            .GroupBy(link => link.RoleId)
            .Select(group => new { RoleId = group.Key, Count = group.Count() })
            .ToDictionaryAsync(row => row.RoleId, row => row.Count, cancellationToken);

        return rows
            .Select(role => new RoleResponse(
                role.Id,
                role.Name ?? string.Empty,
                role.Description,
                RoleNames.All.Contains(role.Name ?? string.Empty),
                role.Name == RoleNames.Admin,
                counts.GetValueOrDefault(role.Id),
                claims.Where(claim => claim.RoleId == role.Id).Select(claim => claim.ClaimValue!).Order(StringComparer.Ordinal).ToList(),
                role.ConcurrencyStamp ?? string.Empty))
            .ToList();
    }
}
