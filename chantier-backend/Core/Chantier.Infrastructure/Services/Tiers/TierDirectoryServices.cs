using Ardalis.Specification;
using Chantier.Core.Abstractions;
using Chantier.Core.DTOs.Tiers;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Paging;
using Chantier.Core.Sites;
using Chantier.Core.Specifications.Tiers;
using Chantier.Core.Tiers;
using Chantier.Infrastructure.Sync;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Tiers;

/// <summary>Metiers (global). Jamais de suppression : desactivation. L'index unique tranche les creations simultanees.</summary>
public sealed class TradeService(IRepositoryBase<Trade> trades, ApplicationDbContext db, TimeProvider time) : ITradeService
{
    public async Task<IReadOnlyList<TradeResponse>> ListAsync(bool includeInactive, CancellationToken cancellationToken = default)
        => (await trades.ListAsync(new TradesListSpecification(includeInactive), cancellationToken)).Select(TradeResponse.From).ToList();

    public async Task<TradeResponse> CreateAsync(TradeInput input, CancellationToken cancellationToken = default)
    {
        var trade = Trade.Create(input);
        await EnsureNameFreeAsync(trade.NormalizedNameFr, null, cancellationToken);

        try
        {
            await trades.AddAsync(trade, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }

        return TradeResponse.From(trade);
    }

    public async Task<TradeResponse> UpdateAsync(Guid tradeId, UpdateTradeDto dto, CancellationToken cancellationToken = default)
    {
        var trade = await LoadAsync(tradeId, cancellationToken);
        await ListRules.EnsureVersionAsync(trade, dto.Version, () => Task.FromResult<object>(TradeResponse.From(trade)));

        trade.Update(dto.Data);
        await EnsureNameFreeAsync(trade.NormalizedNameFr, trade.Id, cancellationToken);

        try
        {
            await trades.UpdateAsync(trade, cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(trade).ReloadAsync(cancellationToken);
            throw new ConflictException(TradeResponse.From(trade));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw NameTaken();
        }

        return TradeResponse.From(trade);
    }

    public async Task<TradeResponse> SetActiveAsync(Guid tradeId, bool active, CancellationToken cancellationToken = default)
    {
        var trade = await LoadAsync(tradeId, cancellationToken);
        if (trade.IsActive != active)
        {
            if (active)
            {
                trade.Activate();
            }
            else
            {
                trade.Deactivate(time.GetUtcNow());
            }

            await trades.UpdateAsync(trade, cancellationToken);
        }

        return TradeResponse.From(trade);
    }

    private async Task<Trade> LoadAsync(Guid tradeId, CancellationToken cancellationToken)
        => await trades.GetByIdAsync(tradeId, cancellationToken) ?? throw new NotFoundException();

    private async Task EnsureNameFreeAsync(string normalizedName, Guid? exceptId, CancellationToken cancellationToken)
    {
        if (await trades.AnyAsync(new TradeByNormalizedNameSpecification(normalizedName, exceptId), cancellationToken))
        {
            throw NameTaken();
        }
    }

    private static DomainRuleException NameTaken() => new(ErrorCodes.MetierExistant, "Un métier de même nom existe déjà.");
}

/// <summary>Projection commune d'une personne : metiers nommes, telephone selon <c>TierPhone.View</c>.</summary>
internal static class TierProjection
{
    public static async Task<Dictionary<Guid, Trade>> TradesOfAsync(
        IRepositoryBase<Trade> trades,
        IEnumerable<Tier> tiers,
        CancellationToken cancellationToken)
    {
        var ids = tiers.SelectMany(tier => tier.Trades).Select(link => link.TradeId).Distinct().ToList();
        return ids.Count == 0
            ? []
            : (await trades.ListAsync(new TradesByIdsSpecification(ids), cancellationToken)).ToDictionary(trade => trade.Id);
    }

    public static List<TierTradeResponse> Trades(Tier tier, IReadOnlyDictionary<Guid, Trade> trades)
        => tier.Trades
            .Where(link => trades.ContainsKey(link.TradeId))
            .Select(link => trades[link.TradeId])
            .OrderBy(trade => trade.NormalizedNameFr, StringComparer.Ordinal)
            .Select(trade => new TierTradeResponse(trade.Id, trade.NameFr, trade.NameAr))
            .ToList();
}

/// <summary>
/// Personnes (tiers), communes a tous les chantiers. Le telephone n'est lu et ecrit qu'avec <c>TierPhone.View</c> ; il n'est jamais
/// journalise. Jamais de suppression : desactivation.
/// </summary>
public sealed class TierService(
    IRepositoryBase<Tier> tiers,
    IRepositoryBase<Trade> trades,
    ApplicationDbContext db,
    IUserPermissions permissions,
    IUserDirectory directory,
    TimeProvider time) : ITierService
{
    public async Task<PagedResult<TierResponse>> ListAsync(TierListQuery query, CancellationToken cancellationToken = default)
    {
        var sort = ListRules.Check(query.Page, query.PageSize, query.Sort, TiersSearchSpecification.SortValues);
        var specification = new TiersSearchSpecification(query.Search, query.TradeId, query.IsActive, sort, query.Page, query.PageSize);

        var total = await tiers.CountAsync(specification, cancellationToken);
        var rows = await tiers.ListAsync(specification, cancellationToken);
        return new PagedResult<TierResponse>(await ToResponsesAsync(rows, cancellationToken), query.Page, query.PageSize, total);
    }

    public async Task<TierResponse> GetAsync(Guid tierId, CancellationToken cancellationToken = default)
        => await ToResponseAsync(await LoadAsync(tierId, cancellationToken), cancellationToken);

    public async Task<TierResponse> CreateAsync(CreateTierDto dto, CancellationToken cancellationToken = default)
    {
        if (await FindByClientIdAsync(dto.ClientId, cancellationToken) is { } existing)
        {
            return await ToResponseAsync(existing, cancellationToken);
        }

        var canEditPhone = await permissions.HasAsync(Permissions.TierPhoneView, cancellationToken);
        var tier = Tier.Create(canEditPhone ? dto.Data : dto.Data with { Phone = null }, dto.ClientId);
        await EnsureTradesAsync(tier.Trades.Select(link => link.TradeId).ToList(), cancellationToken);

        try
        {
            await tiers.AddAsync(tier, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            // Deux envois paralleles du meme clientId : le premier a gagne.
            db.ChangeTracker.Clear();
            var winner = await FindByClientIdAsync(dto.ClientId, cancellationToken) ?? throw new ConflictException();
            return await ToResponseAsync(winner, cancellationToken);
        }

        return await ToResponseAsync(tier, cancellationToken);
    }

    public async Task<TierResponse> UpdateAsync(Guid tierId, UpdateTierDto dto, CancellationToken cancellationToken = default)
    {
        var tier = await LoadAsync(tierId, cancellationToken);
        await ListRules.EnsureVersionAsync(tier, dto.Version, async () => await ToResponseAsync(tier, cancellationToken));

        var before = tier.Trades.Select(link => link.TradeId).ToHashSet();
        tier.Update(dto.Data, await permissions.HasAsync(Permissions.TierPhoneView, cancellationToken));
        // Un metier desactive deja attribue reste ; seuls les ajouts sont controles.
        await EnsureTradesAsync(tier.Trades.Select(link => link.TradeId).Where(id => !before.Contains(id)).ToList(), cancellationToken);

        // Un changement de metiers seul doit aussi faire avancer la version et l'audit de la personne.
        db.Entry(tier).Property(entity => entity.UpdatedAt).IsModified = true;

        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            db.ChangeTracker.Clear();
            throw new ConflictException(await GetAsync(tierId, cancellationToken));
        }

        // Caisse (ADR 0026) : le nom ou les metiers affiches au titulaire doivent etre repris a la prochaine synchronisation.
        await TierSyncTouch.TouchAsync(db, tierId, cancellationToken);

        return await ToResponseAsync(tier, cancellationToken);
    }

    public async Task<TierResponse> SetActiveAsync(Guid tierId, bool active, CancellationToken cancellationToken = default)
    {
        var tier = await LoadAsync(tierId, cancellationToken);
        if (tier.IsActive != active)
        {
            if (active)
            {
                tier.Activate();
            }
            else
            {
                tier.Deactivate(time.GetUtcNow());
            }

            await db.SaveChangesAsync(cancellationToken);
            await TierSyncTouch.TouchAsync(db, tierId, cancellationToken);
        }

        return await ToResponseAsync(tier, cancellationToken);
    }

    private async Task<Tier> LoadAsync(Guid tierId, CancellationToken cancellationToken)
        => await tiers.FirstOrDefaultAsync(new TierByIdSpecification(tierId), cancellationToken) ?? throw new NotFoundException();

    private async Task<Tier?> FindByClientIdAsync(Guid? clientId, CancellationToken cancellationToken)
        => clientId is { } id ? await tiers.FirstOrDefaultAsync(new TierByClientIdSpecification(id), cancellationToken) : null;

    private async Task EnsureTradesAsync(IReadOnlyCollection<Guid> tradeIds, CancellationToken cancellationToken)
    {
        if (tradeIds.Count == 0)
        {
            return;
        }

        var found = await trades.ListAsync(new TradesByIdsSpecification(tradeIds), cancellationToken);
        if (found.Count != tradeIds.Count)
        {
            throw new Core.Exceptions.ValidationException("tradeIds", "Un métier de la liste n'existe pas.");
        }

        if (found.Any(trade => !trade.IsActive))
        {
            throw new DomainRuleException(ErrorCodes.MetierInactif, "Ce métier est désactivé : il ne peut plus être attribué.");
        }
    }

    private async Task<TierResponse> ToResponseAsync(Tier tier, CancellationToken cancellationToken)
        => (await ToResponsesAsync([tier], cancellationToken))[0];

    private async Task<List<TierResponse>> ToResponsesAsync(IReadOnlyCollection<Tier> rows, CancellationToken cancellationToken)
    {
        var names = await directory.GetNamesAsync(
            rows.SelectMany(tier => new[] { tier.CreatedBy, tier.UpdatedBy }.OfType<Guid>()),
            cancellationToken);
        var tradeMap = await TierProjection.TradesOfAsync(trades, rows, cancellationToken);
        var includePhone = await permissions.HasAsync(Permissions.TierPhoneView, cancellationToken);

        string? NameOf(Guid? id) => id is { } key && names.TryGetValue(key, out var name) ? name : null;

        return rows
            .Select(tier => new TierResponse(
                tier.Id, tier.FullName, includePhone ? tier.Phone : null, tier.Address, tier.Wilaya, tier.Commune, tier.Note,
                TierProjection.Trades(tier, tradeMap), tier.IsActive, tier.DeactivatedAt, tier.Version,
                tier.CreatedAt, NameOf(tier.CreatedBy), tier.UpdatedAt, NameOf(tier.UpdatedBy)))
            .ToList();
    }
}
