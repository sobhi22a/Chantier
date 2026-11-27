using Chantier.Core.Entities.Sites;
using Chantier.Core.Exceptions;
using Chantier.Core.Sites;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Sites;

/// <summary>Types d'ouvrage (global). L'index unique tranche les creations simultanees.</summary>
public sealed class SiteTypeService(ApplicationDbContext db, TimeProvider time) : ISiteTypeService
{
    public async Task<IReadOnlyList<SiteTypeResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default)
        => (await db.SiteTypes.AsNoTracking()
                .Where(type => includeInactive || type.IsActive)
                .OrderBy(type => type.Code == SiteType.Other)
                .ThenBy(type => type.NormalizedNameFr)
                .ThenBy(type => type.Id)
                .ToListAsync(cancellationToken))
            .Select(SiteTypeResponse.From)
            .ToList();

    public async Task<SiteTypeResponse> CreateAsync(SiteTypeInput input, CancellationToken cancellationToken = default)
    {
        var type = SiteTypeDefinition.Create(input);
        await EnsureNameFreeAsync(type.NormalizedNameFr, null, cancellationToken);

        // Un type renomme garde son ancien nom pour code : le nouveau prend alors un code numerote.
        for (var number = 2; await db.SiteTypes.AnyAsync(other => other.Code == type.Code, cancellationToken); number++)
        {
            type.UseCodeVariant(number);
        }

        db.SiteTypes.Add(type);
        await SaveAsync(type, cancellationToken);
        return SiteTypeResponse.From(type);
    }

    public async Task<SiteTypeResponse> UpdateAsync(Guid siteTypeId, UpdateSiteTypeDto dto, CancellationToken cancellationToken = default)
    {
        var type = await LoadAsync(siteTypeId, cancellationToken);
        await ListRules.EnsureVersionAsync(type, dto.Version, () => Task.FromResult<object>(SiteTypeResponse.From(type)));

        type.Update(dto.Data);
        await EnsureNameFreeAsync(type.NormalizedNameFr, type.Id, cancellationToken);
        await SaveAsync(type, cancellationToken);
        return SiteTypeResponse.From(type);
    }

    public async Task<SiteTypeResponse> SetActiveAsync(Guid siteTypeId, bool active, CancellationToken cancellationToken = default)
    {
        var type = await LoadAsync(siteTypeId, cancellationToken);
        if (type.IsActive != active)
        {
            if (active)
            {
                type.Activate();
            }
            else
            {
                type.Deactivate(time.GetUtcNow());
            }

            await SaveAsync(type, cancellationToken);
        }

        return SiteTypeResponse.From(type);
    }

    public async Task DeleteAsync(Guid siteTypeId, CancellationToken cancellationToken = default)
    {
        var type = await db.SiteTypes.FirstOrDefaultAsync(candidate => candidate.Id == siteTypeId, cancellationToken);
        if (type is null)
        {
            return;
        }

        // Tous les chantiers, archives compris (ils peuvent etre restaures).
        var used = await db.Sites.IgnoreQueryFilters()
            .AnyAsync(site => site.Type == type.Code && site.DeletedAt == null, cancellationToken);
        type.EnsureDeletable(used);
        db.SiteTypes.Remove(type);
        await SaveAsync(type, cancellationToken);
    }

    private async Task<SiteTypeDefinition> LoadAsync(Guid siteTypeId, CancellationToken cancellationToken)
        => await db.SiteTypes.FirstOrDefaultAsync(type => type.Id == siteTypeId, cancellationToken) ?? throw new NotFoundException();

    private async Task SaveAsync(SiteTypeDefinition type, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(type).ReloadAsync(cancellationToken);
            throw new ConflictException(SiteTypeResponse.From(type));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }
    }

    private async Task EnsureNameFreeAsync(string normalizedName, Guid? exceptId, CancellationToken cancellationToken)
    {
        if (await db.SiteTypes.AnyAsync(type => type.NormalizedNameFr == normalizedName && type.Id != exceptId, cancellationToken))
        {
            throw NameTaken();
        }
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.TypeOuvrageExistant, "Un type d'ouvrage de même nom existe déjà.");
}

/// <summary>Controle du type d'ouvrage saisi sur un chantier.</summary>
internal static class SiteTypeCatalog
{
    /// <summary>
    /// Code enregistre sur le chantier. Un type desactive n'est plus accepte, sauf s'il est deja celui du chantier ou s'il
    /// s'agit d'un type de depart.
    /// </summary>
    public static async Task<string> ResolveAsync(
        ApplicationDbContext db, string code, string? current, CancellationToken cancellationToken)
    {
        var wanted = code.Trim();
        if (string.Equals(wanted, current, StringComparison.OrdinalIgnoreCase))
        {
            return current!;
        }

        var type = await db.SiteTypes.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Code == wanted, cancellationToken);
        return type is not null && (type.IsActive || type.IsSystem)
            ? type.Code
            : throw new Core.Exceptions.ValidationException("type", "Le type d'ouvrage est invalide.");
    }
}
