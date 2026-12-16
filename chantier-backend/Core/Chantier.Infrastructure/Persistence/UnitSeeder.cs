using Chantier.Core.Entities.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Persistence;

/// <summary>Ajoute les unites de depart manquantes. Une unite renommee ou desactivee n'est jamais remise comme avant.</summary>
public sealed class UnitSeeder(ApplicationDbContext db)
{
    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        var existing = await db.Units.IgnoreQueryFilters().Select(unit => unit.Code).ToListAsync(cancellationToken);
        var missing = UnitDefaults.All
            .Where(unit => !existing.Contains(unit.Code, StringComparer.Ordinal))
            .Select(unit => UnitDefinition.CreateSystem(unit.Code, unit.Input))
            .ToList();
        if (missing.Count == 0)
        {
            return;
        }

        db.Units.AddRange(missing);
        await db.SaveChangesAsync(cancellationToken);
    }
}
