using Chantier.Core.Entities.Common;

namespace Chantier.Core.Entities.Tiers;

/// <summary>
/// Affectation d'une personne (tiers) a un chantier, une seule ligne active par couple. Le retrait est une suppression
/// logique tracee. Elle ne donne aucun acces a l'application.
/// </summary>
public class SiteTier : BasicEntity, ISiteScoped
{
    // EF Core
    private SiteTier()
    {
    }

    public Guid SiteId { get; private set; }

    public Guid TierId { get; private set; }

    public static SiteTier Create(Guid siteId, Guid tierId) => new() { SiteId = siteId, TierId = tierId };
}
