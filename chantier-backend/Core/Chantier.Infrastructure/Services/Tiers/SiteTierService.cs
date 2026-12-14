using Ardalis.Specification;
using Chantier.Core.Abstractions;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Specifications.Tiers;
using Chantier.Core.Tiers;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Sync;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Tiers;

/// <summary>
/// Personnes affectees a un chantier. Immediat et trace ; un retrait est une suppression logique. L'acces au chantier est deja
/// controle par <c>[SiteScoped]</c>. Pas encore synchronise vers le telephone (aucune <c>ISyncSource</c>).
/// </summary>
public sealed class SiteTierService(
    IRepositoryBase<SiteTier> links,
    IRepositoryBase<Tier> tiers,
    IRepositoryBase<Trade> trades,
    IRepositoryBase<Site> sites,
    ApplicationDbContext db,
    IUserPermissions permissions) : ISiteTierService
{
    public async Task<IReadOnlyList<SiteTierResponse>> ListAsync(Guid siteId, CancellationToken cancellationToken = default)
    {
        var rows = await links.ListAsync(new SiteTiersBySiteSpecification(siteId), cancellationToken);
        return await ToResponsesAsync(rows, cancellationToken);
    }

    public async Task<SiteTierAssignmentResult> AssignAsync(Guid siteId, Guid tierId, CancellationToken cancellationToken = default)
    {
        await EnsureSiteWritableAsync(siteId, cancellationToken);
        var tier = await tiers.FirstOrDefaultAsync(new TierByIdSpecification(tierId), cancellationToken) ?? throw new NotFoundException();
        if (!tier.IsActive)
        {
            throw new DomainRuleException(ErrorCodes.TiersInactif, "Cette personne est désactivée : elle ne peut pas être affectée.");
        }

        if (await FindAsync(siteId, tierId, cancellationToken) is { } existing)
        {
            return new SiteTierAssignmentResult(await ToResponseAsync(existing, cancellationToken), Created: false);
        }

        var link = SiteTier.Create(siteId, tierId);
        try
        {
            await links.AddAsync(link, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            // Double appui : l'index unique est l'arbitre.
            db.Entry(link).State = EntityState.Detached;
            var winner = await FindAsync(siteId, tierId, cancellationToken) ?? throw new NotFoundException();
            return new SiteTierAssignmentResult(await ToResponseAsync(winner, cancellationToken), Created: false);
        }

        await TierSyncTouch.TouchAttendancesAsync(db, tierId, cancellationToken);
        return new SiteTierAssignmentResult(await ToResponseAsync(link, cancellationToken), Created: true);
    }

    public async Task RemoveAsync(Guid siteId, Guid tierId, CancellationToken cancellationToken = default)
    {
        await EnsureSiteWritableAsync(siteId, cancellationToken);
        if (await FindAsync(siteId, tierId, cancellationToken) is { } existing)
        {
            try
            {
                // Converti en suppression logique par l'intercepteur d'audit.
                await links.DeleteAsync(existing, cancellationToken);
            }
            catch (DbUpdateConcurrencyException)
            {
                // Retire entre-temps par un autre appel : le resultat voulu est deja la.
                db.ChangeTracker.Clear();
            }
        }
    }

    private async Task EnsureSiteWritableAsync(Guid siteId, CancellationToken cancellationToken)
    {
        var site = await sites.GetByIdAsync(siteId, cancellationToken) ?? throw new NotFoundException();
        if (site.ArchivedAt is not null)
        {
            throw new DomainRuleException(ErrorCodes.ChantierArchive, "Ce chantier est archivé : il est en lecture seule.");
        }
    }

    private Task<SiteTier?> FindAsync(Guid siteId, Guid tierId, CancellationToken cancellationToken)
        => links.FirstOrDefaultAsync(new SiteTierByTierSpecification(siteId, tierId), cancellationToken);

    private async Task<SiteTierResponse> ToResponseAsync(SiteTier link, CancellationToken cancellationToken)
        => (await ToResponsesAsync([link], cancellationToken)).FirstOrDefault() ?? throw new NotFoundException();

    private async Task<List<SiteTierResponse>> ToResponsesAsync(IReadOnlyCollection<SiteTier> rows, CancellationToken cancellationToken)
    {
        if (rows.Count == 0)
        {
            return [];
        }

        var people = (await tiers.ListAsync(new TiersByIdsSpecification(rows.Select(link => link.TierId).ToList()), cancellationToken))
            .ToDictionary(tier => tier.Id);
        var tradeMap = await TierProjection.TradesOfAsync(trades, people.Values, cancellationToken);
        var includePhone = await permissions.HasAsync(Permissions.TierPhoneView, cancellationToken);

        return rows
            .Where(link => people.ContainsKey(link.TierId))
            .Select(link => (Link: link, Tier: people[link.TierId]))
            .OrderBy(pair => pair.Tier.NormalizedName, StringComparer.Ordinal)
            .Select(pair => new SiteTierResponse(
                pair.Tier.Id, pair.Tier.FullName, includePhone ? pair.Tier.Phone : null,
                TierProjection.Trades(pair.Tier, tradeMap), pair.Tier.IsActive, pair.Link.CreatedAt))
            .ToList();
    }
}
