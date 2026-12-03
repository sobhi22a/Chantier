using Chantier.Core.Entities.Tiers;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Sync;

/// <summary>
/// Caisse (ADR 0026) : <c>sitePerson</c> porte le nom et les metiers du tiers, pas seulement l'affectation elle-meme. Un renommage ou un
/// changement de metier doit donc « toucher » (faire avancer le <c>rowversion</c> de) chaque affectation de ce tiers pour que la prochaine
/// synchronisation la reprenne, comme <see cref="SyncTouch"/> le fait pour une affectation de chantier.
/// </summary>
internal static class TierSyncTouch
{
    public static Task TouchAsync(ApplicationDbContext db, Guid tierId, CancellationToken cancellationToken = default)
        => db.SiteTiers
            .Where(link => link.TierId == tierId)
            .ExecuteUpdateAsync(set => set.SetProperty(link => link.UpdatedAt, link => link.UpdatedAt), cancellationToken);
}
