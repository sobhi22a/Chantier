using Chantier.Core.Entities.Materials;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Materials;

/// <summary>Unites de mesure (global) : libelles modifiables, jamais les codes ni les conversions.</summary>
public sealed class UnitService(ApplicationDbContext db, TimeProvider time) : IUnitService
{
    public async Task<IReadOnlyList<UnitResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default)
    {
        var units = await db.Units.AsNoTracking()
            .Where(unit => includeInactive || unit.IsActive)
            .ToListAsync(cancellationToken);

        // Ordre du contrat (MeasureUnit), pas l'ordre alphabetique : « m² » avant « T ».
        var order = UnitDefaults.All.Select((unit, index) => (unit.Code, index)).ToDictionary(pair => pair.Code, pair => pair.index);
        return units
            .OrderBy(unit => order.GetValueOrDefault(unit.Code, int.MaxValue))
            .ThenBy(unit => unit.Code, StringComparer.Ordinal)
            .Select(UnitResponse.From)
            .ToList();
    }

    public async Task<UnitResponse> UpdateAsync(Guid unitId, UpdateUnitDto dto, CancellationToken cancellationToken = default)
    {
        var unit = await LoadAsync(unitId, cancellationToken);
        await ListRules.EnsureVersionAsync(unit, dto.Version, () => Task.FromResult<object>(UnitResponse.From(unit)));

        unit.Update(dto.Data);
        if (await db.Units.AnyAsync(other => other.NormalizedNameFr == unit.NormalizedNameFr && other.Id != unit.Id, cancellationToken))
        {
            throw NameTaken();
        }

        await SaveAsync(unit, cancellationToken);
        return UnitResponse.From(unit);
    }

    public async Task<UnitResponse> SetActiveAsync(Guid unitId, bool active, CancellationToken cancellationToken = default)
    {
        var unit = await LoadAsync(unitId, cancellationToken);
        if (unit.IsActive != active)
        {
            if (active)
            {
                unit.Activate();
            }
            else
            {
                unit.Deactivate(time.GetUtcNow());
            }

            await SaveAsync(unit, cancellationToken);
        }

        return UnitResponse.From(unit);
    }

    private async Task<UnitDefinition> LoadAsync(Guid unitId, CancellationToken cancellationToken)
        => await db.Units.FirstOrDefaultAsync(unit => unit.Id == unitId, cancellationToken) ?? throw new NotFoundException();

    private async Task SaveAsync(UnitDefinition unit, CancellationToken cancellationToken)
    {
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(unit).ReloadAsync(cancellationToken);
            throw new ConflictException(UnitResponse.From(unit));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.UniteExistante, "Une unité de même nom existe déjà.");
}
