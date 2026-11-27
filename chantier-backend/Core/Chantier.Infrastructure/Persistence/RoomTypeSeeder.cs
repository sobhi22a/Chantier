using Chantier.Core.Entities.Sites;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Persistence;

/// <summary>Ajoute les types de local de depart manquants. Un type renomme ou desactive n'est jamais remis comme avant.</summary>
public sealed class RoomTypeSeeder(ApplicationDbContext db)
{
    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        var existing = await db.RoomTypes.IgnoreQueryFilters().Select(type => type.Code).ToListAsync(cancellationToken);
        var missing = RoomType.Defaults
            .Where(type => !existing.Contains(type.Code, StringComparer.OrdinalIgnoreCase))
            .Select(type => RoomTypeDefinition.CreateSystem(type.Code, new RoomTypeInput(type.NameFr, type.NameAr)))
            .ToList();
        if (missing.Count == 0)
        {
            return;
        }

        db.RoomTypes.AddRange(missing);
        await db.SaveChangesAsync(cancellationToken);
    }
}
