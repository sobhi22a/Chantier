using Chantier.Core.Entities.Sites;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Persistence;

/// <summary>Ajoute les types d'ouvrage de depart manquants. Un type renomme ou desactive n'est jamais remis comme avant.</summary>
public sealed class SiteTypeSeeder(ApplicationDbContext db)
{
    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        var existing = await db.SiteTypes.IgnoreQueryFilters().Select(type => type.Code).ToListAsync(cancellationToken);
        var missing = SiteType.Defaults
            .Where(type => !existing.Contains(type.Code, StringComparer.OrdinalIgnoreCase))
            .Select(type => SiteTypeDefinition.CreateSystem(type.Code, new SiteTypeInput(type.NameFr, type.NameAr)))
            .ToList();
        if (missing.Count == 0)
        {
            return;
        }

        db.SiteTypes.AddRange(missing);
        await db.SaveChangesAsync(cancellationToken);
    }
}
