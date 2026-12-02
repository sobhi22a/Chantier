using System.Security.Cryptography;
using Chantier.Core.Abstractions;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Sites;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Cash;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Chantier.Infrastructure.Services;

/// <summary>
/// Comptes utilisateurs (US-SOCLE-004), calque sur la gestion des comptes de Kardinal : creation avec mot de passe
/// provisoire genere, modification, role unique (H-01), desactivation sans suppression (H-13), reinitialisation.
/// Les journaux ne contiennent que des identifiants GUID : jamais de nom, d'identifiant de connexion, de telephone ni de mot de passe.
/// </summary>
public sealed class UserAdminService(
    UserManager<AppUser> users,
    RoleManager<AppRole> roles,
    ApplicationDbContext db,
    IUserStatusProvider status,
    ILoginAttemptTracker attempts,
    IUserPermissions permissions,
    ICurrentUser currentUser,
    IUserDirectory directory,
    TimeProvider time,
    ILogger<UserAdminService> logger) : IUserAdminService
{
    private const int UserNameMinLength = 3;
    private const int UserNameMaxLength = 64;
    private const int FullNameMaxLength = 150;

    /// <summary>Sans caracteres ambigus (0/o, 1/l/i) : le mot de passe provisoire est recopie a la main.</summary>
    private const string Letters = "abcdefghjkmnpqrstuvwxyz";
    private const string Digits = "23456789";

    /// <summary>Verrou commun a tout ce qui peut retirer un administrateur actif (CA-004.6).</summary>
    private const string AdminLock = "user-administrators";

    private static readonly string[] SortValues = ["fullName", "-fullName", "userName", "-userName", "createdAt", "-createdAt"];

    public async Task<PagedResult<UserResponse>> ListAsync(UserListQuery query, CancellationToken cancellationToken = default)
    {
        var sort = ListRules.Check(query.Page, query.PageSize, query.Sort, SortValues);
        var source = db.Users.AsNoTracking();

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var text = query.Search.Trim();
            source = source.Where(user => EF.Functions.Collate(user.FullName, "French_CI_AI").Contains(text) || user.UserName!.Contains(text));
        }

        if (!string.IsNullOrWhiteSpace(query.Role))
        {
            var normalized = roles.NormalizeKey(query.Role.Trim());
            source = source.Where(user => db.UserRoles.Any(link => link.UserId == user.Id
                && db.Roles.Any(role => role.Id == link.RoleId && role.NormalizedName == normalized)));
        }

        if (query.IsActive is { } active)
        {
            source = source.Where(user => user.IsActive == active);
        }

        var ordered = sort switch
        {
            "-fullName" => source.OrderByDescending(user => user.FullName),
            "userName" => source.OrderBy(user => user.UserName),
            "-userName" => source.OrderByDescending(user => user.UserName),
            "createdAt" => source.OrderBy(user => user.CreatedAt),
            "-createdAt" => source.OrderByDescending(user => user.CreatedAt),
            _ => source.OrderBy(user => user.FullName),
        };

        var total = await source.CountAsync(cancellationToken);
        var rows = await ordered.ThenBy(user => user.Id)
            .Skip((query.Page - 1) * query.PageSize)
            .Take(query.PageSize)
            .ToListAsync(cancellationToken);

        return new PagedResult<UserResponse>(await ToResponsesAsync(rows, cancellationToken), query.Page, query.PageSize, total);
    }

    public async Task<UserResponse> GetAsync(Guid userId, CancellationToken cancellationToken = default)
        => await ToResponseAsync(await LoadAsync(userId), cancellationToken);

    public async Task<UserCredentialsResponse> CreateAsync(CreateUserDto dto, CancellationToken cancellationToken = default)
    {
        var errors = new ErrorCollector();
        var userName = dto.UserName?.Trim() ?? string.Empty;
        if (userName.Length is < UserNameMinLength or > UserNameMaxLength)
        {
            errors.Add("userName", $"L'identifiant doit contenir de {UserNameMinLength} à {UserNameMaxLength} caractères.");
        }
        else if (userName.Any(character => !users.Options.User.AllowedUserNameCharacters.Contains(character)))
        {
            errors.Add("userName", "Lettres sans accent, chiffres et les signes - . _ @ + seulement.");
        }

        var fullName = CheckFullName(dto.FullName, errors);
        var language = CheckLanguage(dto.Language, errors);
        var phone = CheckPhone(dto.Phone, errors);
        var role = await CheckRoleAsync(dto.Role, errors);
        errors.ThrowIfAny();

        var password = GenerateTemporaryPassword();
        AppUser user;
        try
        {
            user = await DbTransactions.RunAsync(
                db,
                async () =>
                {
                    var created = AppUser.Create(userName, fullName, language, phone, mustChangePassword: true);
                    created.CreatedAt = time.GetUtcNow();
                    created.CreatedBy = currentUser.Id;
                    Ensure(await users.CreateAsync(created, password));
                    Ensure(await users.AddToRoleAsync(created, role!));
                    return created;
                },
                cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw UserNameTaken();
        }

        logger.LogInformation("Compte créé {UserId} par {ActorId}", user.Id, currentUser.Id);
        return new UserCredentialsResponse(await ToResponseAsync(user, cancellationToken), password);
    }

    public async Task<UserResponse> UpdateAsync(Guid userId, UpdateUserDto dto, CancellationToken cancellationToken = default)
    {
        var errors = new ErrorCollector();
        var fullName = CheckFullName(dto.FullName, errors);
        var language = CheckLanguage(dto.Language, errors);
        var canEditPhone = await permissions.HasAsync(Permissions.UserPhoneView, cancellationToken);
        var phone = canEditPhone ? CheckPhone(dto.Phone, errors) : null;
        var role = await CheckRoleAsync(dto.Role, errors);
        errors.ThrowIfAny();

        var user = await DbTransactions.RunAsync(
            db,
            async () =>
            {
                await AppLocks.AcquireAsync(db, AdminLock, cancellationToken);
                // Meme verrou que l'ouverture d'une caisse pour ce titulaire (A-9).
                await AppLocks.AcquireAsync(db, CashLocks.Holder(userId), cancellationToken);
                var current = await LoadAsync(userId);
                if (!string.Equals(current.ConcurrencyStamp, dto.Version, StringComparison.Ordinal))
                {
                    throw new ConflictException(await ToResponseAsync(current, cancellationToken));
                }

                var previousRoles = await users.GetRolesAsync(current);
                var roleChanged = previousRoles.Count != 1 || !string.Equals(previousRoles[0], role, StringComparison.Ordinal);
                if (roleChanged && previousRoles.Contains(RoleNames.Admin))
                {
                    await EnsureAnotherAdminAsync(current, cancellationToken);
                }

                if (roleChanged)
                {
                    await CashOpenBoxes.EnsureNoneAsync(db, siteId: null, userId, cancellationToken);
                }

                current.FullName = fullName;
                current.Language = language;
                if (canEditPhone)
                {
                    current.PhoneNumber = phone;
                }

                MarkUpdated(current);
                Ensure(await users.UpdateAsync(current));

                if (roleChanged)
                {
                    Ensure(await users.RemoveFromRolesAsync(current, previousRoles));
                    Ensure(await users.AddToRoleAsync(current, role!));
                    // Les sessions web portent l'ancien role : elles tombent ; le mobile renouvelle son jeton.
                    Ensure(await users.UpdateSecurityStampAsync(current));
                }

                return current;
            },
            cancellationToken);

        status.Invalidate(userId);
        logger.LogInformation("Compte modifié {UserId} par {ActorId}", userId, currentUser.Id);
        return await ToResponseAsync(user, cancellationToken);
    }

    public async Task<UserResponse> SetActiveAsync(Guid userId, bool active, CancellationToken cancellationToken = default)
    {
        var user = await DbTransactions.RunAsync(
            db,
            async () =>
            {
                await AppLocks.AcquireAsync(db, AdminLock, cancellationToken);
                var current = await LoadAsync(userId);
                if (current.IsActive == active)
                {
                    return current;
                }

                if (!active && await users.IsInRoleAsync(current, RoleNames.Admin))
                {
                    await EnsureAnotherAdminAsync(current, cancellationToken);
                }

                current.IsActive = active;
                current.DeactivatedAt = active ? null : time.GetUtcNow();
                MarkUpdated(current);
                Ensure(await users.UpdateSecurityStampAsync(current));
                if (!active)
                {
                    await RevokeRefreshTokensAsync(current.Id, cancellationToken);
                }

                logger.LogInformation("Compte {UserId} actif={IsActive} par {ActorId}", current.Id, active, currentUser.Id);
                return current;
            },
            cancellationToken);

        status.Invalidate(userId);
        return await ToResponseAsync(user, cancellationToken);
    }

    public async Task<UserCredentialsResponse> ResetPasswordAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        var password = GenerateTemporaryPassword();
        var user = await DbTransactions.RunAsync(
            db,
            async () =>
            {
                var current = await LoadAsync(userId);
                current.MustChangePassword = true;
                MarkUpdated(current);
                Ensure(await users.RemovePasswordAsync(current));
                Ensure(await users.AddPasswordAsync(current, password));
                Ensure(await users.UpdateSecurityStampAsync(current));
                await RevokeRefreshTokensAsync(current.Id, cancellationToken);
                return current;
            },
            cancellationToken);

        status.Invalidate(userId);
        attempts.Reset((user.UserName ?? string.Empty).Trim().ToUpperInvariant());
        logger.LogInformation("Mot de passe réinitialisé {UserId} par {ActorId}", userId, currentUser.Id);
        return new UserCredentialsResponse(await ToResponseAsync(user, cancellationToken), password);
    }

    private async Task<AppUser> LoadAsync(Guid userId)
        => await users.FindByIdAsync(userId.ToString()) ?? throw new NotFoundException();

    private async Task EnsureAnotherAdminAsync(AppUser user, CancellationToken cancellationToken)
    {
        var admin = roles.NormalizeKey(RoleNames.Admin);
        var another = await db.Users.AnyAsync(
            other => other.Id != user.Id && other.IsActive
                && db.UserRoles.Any(link => link.UserId == other.Id
                    && db.Roles.Any(role => role.Id == link.RoleId && role.NormalizedName == admin)),
            cancellationToken);
        if (!another)
        {
            throw new DomainRuleException(ErrorCodes.DernierAdministrateur, "Il doit rester au moins un administrateur actif.");
        }
    }

    private async Task RevokeRefreshTokensAsync(Guid userId, CancellationToken cancellationToken)
    {
        var now = time.GetUtcNow();
        await db.RefreshTokens
            .Where(token => token.UserId == userId && token.RevokedAt == null)
            .ExecuteUpdateAsync(update => update.SetProperty(token => token.RevokedAt, now), cancellationToken);
    }

    private void MarkUpdated(AppUser user)
    {
        user.UpdatedAt = time.GetUtcNow();
        user.UpdatedBy = currentUser.Id;
    }

    private static string CheckFullName(string? value, ErrorCollector errors)
    {
        var fullName = value?.Trim() ?? string.Empty;
        if (fullName.Length == 0)
        {
            errors.Add("fullName", "Le nom complet est obligatoire.");
        }
        else if (fullName.Length > FullNameMaxLength)
        {
            errors.Add("fullName", $"Trop long ({FullNameMaxLength} caractères au maximum).");
        }

        return fullName;
    }

    private static string CheckLanguage(string? value, ErrorCollector errors)
    {
        if (!AppUser.IsSupportedLanguage(value))
        {
            errors.Add("language", "La langue doit être « fr » ou « ar ».");
        }

        return value ?? AppUser.French;
    }

    private static string? CheckPhone(string? value, ErrorCollector errors)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return null;
        }

        var phone = Supplier.NormalizePhone(value);
        if (phone is null)
        {
            errors.Add("phone", "Le téléphone doit être un numéro algérien (05, 06 ou 07 suivi de 8 chiffres).");
        }

        return phone;
    }

    /// <summary>Aucun role par defaut (CA-004.3) ; renvoie le nom exact enregistre.</summary>
    private async Task<string?> CheckRoleAsync(string? value, ErrorCollector errors)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            errors.Add("roleName", "Le rôle est obligatoire.");
            return null;
        }

        var role = await roles.FindByNameAsync(value.Trim());
        if (role is null)
        {
            errors.Add("roleName", "Rôle inconnu.");
        }

        return role?.Name;
    }

    private static string GenerateTemporaryPassword()
        => string.Concat(RandomNumberGenerator.GetString(Letters, 6), RandomNumberGenerator.GetString(Digits, 4));

    private static DomainRuleException UserNameTaken()
        => new(ErrorCodes.IdentifiantExistant, "Identifiant déjà utilisé.");

    private static void Ensure(IdentityResult result)
    {
        if (result.Succeeded)
        {
            return;
        }

        if (result.Errors.Any(error => error.Code == nameof(IdentityErrorDescriber.DuplicateUserName)))
        {
            throw UserNameTaken();
        }

        if (result.Errors.Any(error => error.Code == nameof(IdentityErrorDescriber.ConcurrencyFailure)))
        {
            throw new ConflictException();
        }

        // Codes Identity seulement : leurs descriptions peuvent reprendre l'identifiant saisi.
        throw new InvalidOperationException($"Opération sur le compte refusée ({string.Join(", ", result.Errors.Select(error => error.Code))}).");
    }

    private async Task<UserResponse> ToResponseAsync(AppUser user, CancellationToken cancellationToken)
        => (await ToResponsesAsync([user], cancellationToken))[0];

    private async Task<List<UserResponse>> ToResponsesAsync(IReadOnlyCollection<AppUser> rows, CancellationToken cancellationToken)
    {
        var ids = rows.Select(user => user.Id).ToList();
        var people = await directory.GetNamesAndRolesAsync(ids, cancellationToken);
        var authors = await directory.GetNamesAsync(
            rows.SelectMany(user => new[] { user.CreatedBy, user.UpdatedBy }.OfType<Guid>()),
            cancellationToken);
        var includePhone = await permissions.HasAsync(Permissions.UserPhoneView, cancellationToken);

        string? NameOf(Guid? id) => id is { } key && authors.TryGetValue(key, out var name) ? name : null;

        return rows
            .Select(user => new UserResponse(
                user.Id,
                user.UserName ?? string.Empty,
                user.FullName,
                people.TryGetValue(user.Id, out var person) ? person.Role : string.Empty,
                user.Language,
                includePhone ? user.PhoneNumber : null,
                user.IsActive,
                user.DeactivatedAt,
                user.MustChangePassword,
                user.ConcurrencyStamp ?? string.Empty,
                user.CreatedAt,
                NameOf(user.CreatedBy),
                user.UpdatedAt,
                NameOf(user.UpdatedBy)))
            .ToList();
    }
}
