using Chantier.Core.Entities.Sites;
using Chantier.Core.Exceptions;
using Chantier.Core.Sites;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Sites;

/// <summary>Types de local (global). L'index unique tranche les creations simultanees.</summary>
public sealed class RoomTypeService(ApplicationDbContext db, TimeProvider time) : IRoomTypeService
{
    public async Task<IReadOnlyList<RoomTypeResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default)
        => (await db.RoomTypes.AsNoTracking()
                .Where(type => includeInactive || type.IsActive)
                .OrderBy(type => type.Code == RoomType.Other)
                .ThenBy(type => type.NormalizedNameFr)
                .ThenBy(type => type.Id)
                .ToListAsync(cancellationToken))
            .Select(RoomTypeResponse.From)
            .ToList();

    public async Task<RoomTypeResponse> CreateAsync(RoomTypeInput input, CancellationToken cancellationToken = default)
    {
        var type = RoomTypeDefinition.Create(input);
        await EnsureNameFreeAsync(type.NormalizedNameFr, null, cancellationToken);

        // Un type renomme garde son ancien nom pour code : le nouveau prend alors un code numerote.
        for (var number = 2; await db.RoomTypes.AnyAsync(other => other.Code == type.Code, cancellationToken); number++)
        {
            type.UseCodeVariant(number);
        }

        db.RoomTypes.Add(type);
        await SaveAsync(type, cancellationToken);
        return RoomTypeResponse.From(type);
    }

    public async Task<RoomTypeResponse> UpdateAsync(Guid roomTypeId, UpdateRoomTypeDto dto, CancellationToken cancellationToken = default)
    {
        var type = await LoadAsync(roomTypeId, cancellationToken);
        await ListRules.EnsureVersionAsync(type, dto.Version, () => Task.FromResult<object>(RoomTypeResponse.From(type)));

        type.Update(dto.Data);
        await EnsureNameFreeAsync(type.NormalizedNameFr, type.Id, cancellationToken);
        await SaveAsync(type, cancellationToken);
        return RoomTypeResponse.From(type);
    }

    public async Task<RoomTypeResponse> SetActiveAsync(Guid roomTypeId, bool active, CancellationToken cancellationToken = default)
    {
        var type = await LoadAsync(roomTypeId, cancellationToken);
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

        return RoomTypeResponse.From(type);
    }

    public async Task DeleteAsync(Guid roomTypeId, CancellationToken cancellationToken = default)
    {
        var type = await db.RoomTypes.FirstOrDefaultAsync(candidate => candidate.Id == roomTypeId, cancellationToken);
        if (type is null)
        {
            return;
        }

        // Zones de tous les chantiers, archivees comprises (elles peuvent etre restaurees).
        var used = await db.Zones.IgnoreQueryFilters()
            .AnyAsync(zone => zone.RoomType == type.Code && zone.DeletedAt == null, cancellationToken);
        type.EnsureDeletable(used);
        db.RoomTypes.Remove(type);
        await SaveAsync(type, cancellationToken);
    }

    private async Task<RoomTypeDefinition> LoadAsync(Guid roomTypeId, CancellationToken cancellationToken)
        => await db.RoomTypes.FirstOrDefaultAsync(type => type.Id == roomTypeId, cancellationToken) ?? throw new NotFoundException();

    private async Task SaveAsync(RoomTypeDefinition type, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(type).ReloadAsync(cancellationToken);
            throw new ConflictException(RoomTypeResponse.From(type));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }
    }

    private async Task EnsureNameFreeAsync(string normalizedName, Guid? exceptId, CancellationToken cancellationToken)
    {
        if (await db.RoomTypes.AnyAsync(type => type.NormalizedNameFr == normalizedName && type.Id != exceptId, cancellationToken))
        {
            throw NameTaken();
        }
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.TypeLocalExistant, "Un type de local de même nom existe déjà.");
}

/// <summary>Controle du type de local saisi sur une zone.</summary>
internal static class RoomTypeCatalog
{
    /// <summary>
    /// Code enregistre sur la zone. Un type desactive n'est plus accepte, sauf s'il est deja celui de la zone ou s'il s'agit
    /// d'un type de depart (l'application mobile les propose toujours : une saisie hors ligne n'est pas perdue).
    /// </summary>
    public static async Task<string?> ResolveAsync(
        ApplicationDbContext db, string? code, string? current, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(code))
        {
            return null;
        }

        var wanted = code.Trim();
        if (string.Equals(wanted, current, StringComparison.OrdinalIgnoreCase))
        {
            return current;
        }

        var type = await db.RoomTypes.AsNoTracking().FirstOrDefaultAsync(candidate => candidate.Code == wanted, cancellationToken);
        return type is not null && (type.IsActive || type.IsSystem)
            ? type.Code
            : throw new Core.Exceptions.ValidationException("roomType", "Le type de local est invalide.");
    }
}
