using Ardalis.Specification;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Materials;

namespace Chantier.Core.Specifications.Tiers;

/// <summary>Métiers triés par nom ; les désactivés sur demande seulement.</summary>
public sealed class TradesListSpecification : Specification<Trade>
{
    public TradesListSpecification(bool includeInactive)
    {
        if (!includeInactive)
        {
            Query.Where(trade => trade.IsActive);
        }

        Query.OrderBy(trade => trade.NormalizedNameFr).ThenBy(trade => trade.Id);
    }
}

public sealed class TradeByNormalizedNameSpecification : Specification<Trade>, ISingleResultSpecification<Trade>
{
    public TradeByNormalizedNameSpecification(string normalizedName, Guid? exceptId = null)
    {
        Query.Where(trade => trade.NormalizedNameFr == normalizedName);
        if (exceptId is { } except)
        {
            Query.Where(trade => trade.Id != except);
        }
    }
}

public sealed class TradesByIdsSpecification : Specification<Trade>
{
    public TradesByIdsSpecification(IReadOnlyCollection<Guid> ids)
    {
        Query.Where(trade => ids.Contains(trade.Id));
    }
}

/// <summary>
/// Personnes : recherche sur le nom (sans casse ni accents), filtres métier et état, tri.
/// Tri et pagination ne servent que pour <c>ListAsync</c> : <c>CountAsync</c> n'évalue que les critères.
/// </summary>
public sealed class TiersSearchSpecification : Specification<Tier>
{
    public static readonly string[] SortValues = ["name", "-name", "createdAt", "-createdAt"];

    public TiersSearchSpecification(string? search, Guid? tradeId, bool? isActive, string sort = "name", int page = 1, int pageSize = 50)
    {
        Query.Where(tier => tier.UserId == null);

        if (!string.IsNullOrWhiteSpace(search))
        {
            var normalized = NameNormalizer.Normalize(search);
            Query.Where(tier => tier.NormalizedName.Contains(normalized));
        }

        if (tradeId is { } trade)
        {
            Query.Where(tier => tier.Trades.Any(link => link.TradeId == trade));
        }

        if (isActive is { } active)
        {
            Query.Where(tier => tier.IsActive == active);
        }

        Query.Include(tier => tier.Trades);

        switch (sort)
        {
            case "-name":
                Query.OrderByDescending(tier => tier.NormalizedName).ThenBy(tier => tier.Id);
                break;
            case "createdAt":
                Query.OrderBy(tier => tier.CreatedAt).ThenBy(tier => tier.Id);
                break;
            case "-createdAt":
                Query.OrderByDescending(tier => tier.CreatedAt).ThenBy(tier => tier.Id);
                break;
            default:
                Query.OrderBy(tier => tier.NormalizedName).ThenBy(tier => tier.Id);
                break;
        }

        Query.Skip((page - 1) * pageSize).Take(pageSize);
    }
}

public sealed class TierByIdSpecification : Specification<Tier>, ISingleResultSpecification<Tier>
{
    public TierByIdSpecification(Guid tierId)
    {
        Query.Where(tier => tier.Id == tierId && tier.UserId == null).Include(tier => tier.Trades);
    }
}

public sealed class TierByClientIdSpecification : Specification<Tier>, ISingleResultSpecification<Tier>
{
    public TierByClientIdSpecification(Guid clientId)
    {
        Query.Where(tier => tier.ClientId == clientId).Include(tier => tier.Trades);
    }
}

public sealed class TiersByIdsSpecification : Specification<Tier>
{
    public TiersByIdsSpecification(IReadOnlyCollection<Guid> ids)
    {
        Query.Where(tier => ids.Contains(tier.Id)).Include(tier => tier.Trades);
    }
}

public sealed class SiteTiersBySiteSpecification : Specification<SiteTier>
{
    public SiteTiersBySiteSpecification(Guid siteId)
    {
        Query.Where(link => link.SiteId == siteId);
    }
}

public sealed class SiteTierByTierSpecification : Specification<SiteTier>, ISingleResultSpecification<SiteTier>
{
    public SiteTierByTierSpecification(Guid siteId, Guid tierId)
    {
        Query.Where(link => link.SiteId == siteId && link.TierId == tierId);
    }
}
