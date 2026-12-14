using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Tiers;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Sites;
using Chantier.Core.Sync;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.Services.Cash;
using Chantier.Infrastructure.Services.Materials;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Sync;

/// <summary>
/// Catalogue des categories de caisse : entite <b>globale</b>, recue par le titulaire seulement (le mobile de la direction ne saisit
/// aucune depense). Jamais supprimee (desactivee) : aucune pierre tombale.
/// </summary>
public sealed class CashCategorySyncSource(ApplicationDbContext db) : ISyncSource
{
    public async Task<IReadOnlyList<SyncChangeRow>> ReadAsync(SyncScope scope, ulong since, ulong upper, int take, CancellationToken cancellationToken = default)
    {
        // Entite globale, mais toujours non vide (seedee a la migration) : contrairement a product/supplier (vides par defaut), un pull limite
        // a un seul chantier (`?siteId=`) renverrait quand meme ces lignes sans filtre ici, cassant l'hypothese « toutes les lignes de ce chantier ».
        if (!scope.Permissions.Contains(Permissions.CashBoxesUse) || scope.SiteFilter is not null)
        {
            return [];
        }

        var categories = await db.CashCategories.AsNoTracking()
            .Where(category => category.RowVersion > since && category.RowVersion < upper)
            .OrderBy(category => category.RowVersion)
            .Take(take)
            .ToListAsync(cancellationToken);

        return categories.Select(category => new SyncChangeRow(SyncEntities.CashCategory, category.Id, null, category.RowVersion, CashCategoryResponse.From(category))).ToList();
    }
}

/// <summary>
/// Personnes affectees aux chantiers du titulaire (nom et metiers seulement, jamais telephone ni tarif, ADR 0026) : aide a choisir qui est
/// paye hors ligne. <c>Id</c> de la ligne = celui de l'affectation (<see cref="SiteTier"/>) : un retrait produit une pierre tombale.
/// Un renommage ou un changement de metier du tiers « touche » ses affectations (<see cref="TierSyncTouch"/>) pour etre repris ici.
/// </summary>
public sealed class SitePersonSyncSource(ApplicationDbContext db) : ISyncSource
{
    public async Task<IReadOnlyList<SyncChangeRow>> ReadAsync(SyncScope scope, ulong since, ulong upper, int take, CancellationToken cancellationToken = default)
    {
        // Les memes personnes servent a la caisse (qui est paye) et au pointage (ADR 0027).
        if (!scope.Permissions.Contains(Permissions.CashBoxesUse) && !scope.Permissions.Contains(Permissions.AttendanceUpdate))
        {
            return [];
        }

        var query = db.SiteTiers.AsNoTracking()
            .IgnoreQueryFilters([QueryFilterNames.SoftDelete])
            .Where(link => link.RowVersion > since && link.RowVersion < upper);
        query = Filtered(query, scope);

        var links = await query.OrderBy(link => link.RowVersion).Take(take).ToListAsync(cancellationToken);
        if (links.Count == 0)
        {
            return [];
        }

        var tierIds = links.Select(link => link.TierId).Distinct().ToList();
        var tiers = await db.Tiers.AsNoTracking().IgnoreQueryFilters([QueryFilterNames.SoftDelete])
            .Where(tier => tierIds.Contains(tier.Id))
            .Select(tier => new { tier.Id, tier.FullName, tier.IsActive })
            .ToDictionaryAsync(tier => tier.Id, cancellationToken);
        var tradeNames = await db.Set<TierTrade>().AsNoTracking()
            .Where(link => tierIds.Contains(link.TierId))
            .Join(db.Trades.AsNoTracking(), link => link.TradeId, trade => trade.Id, (link, trade) => new { link.TierId, trade.NameFr, trade.NameAr, trade.NormalizedNameFr })
            .ToListAsync(cancellationToken);
        var tradesByTier = tradeNames
            .GroupBy(row => row.TierId)
            .ToDictionary(group => group.Key, group => (IReadOnlyList<SyncTradeRef>)group
                .OrderBy(row => row.NormalizedNameFr, StringComparer.Ordinal)
                .Select(row => new SyncTradeRef(row.NameFr, row.NameAr))
                .ToList());

        return links.Select(link =>
        {
            if (link.IsDeleted || !tiers.TryGetValue(link.TierId, out var tier))
            {
                return new SyncChangeRow(SyncEntities.SitePerson, link.Id, link.SiteId, link.RowVersion, null);
            }

            var data = new SyncSitePersonData(
                link.Id, link.SiteId, link.TierId, tier.FullName, tradesByTier.GetValueOrDefault(link.TierId, []), tier.IsActive);
            return new SyncChangeRow(SyncEntities.SitePerson, link.Id, link.SiteId, link.RowVersion, data);
        }).ToList();
    }

    private static IQueryable<SiteTier> Filtered(IQueryable<SiteTier> query, SyncScope scope)
    {
        if (scope.SiteFilter is { } siteId)
        {
            return query.Where(link => link.SiteId == siteId);
        }

        return scope.VisibleSiteIds is { } visible ? query.Where(link => visible.Contains(link.SiteId)) : query;
    }
}

/// <summary>
/// Caisses : le titulaire reçoit les siennes, en forme complete (<see cref="CashBoxResponse"/>) ; la direction reçoit toutes les caisses
/// <b>ouvertes</b>, sans filtre d'affectation, en forme reduite <b>sans aucun montant</b> (<see cref="CashBoxOverviewSyncData"/>) ; une pierre
/// tombale lui est envoyee a la cloture. Un role qui aurait les deux droits reçoit la forme complete (prioritaire).
/// </summary>
public sealed class CashBoxSyncSource(ApplicationDbContext db, CashProjector projector, IUserDirectory directory) : ISyncSource
{
    public async Task<IReadOnlyList<SyncChangeRow>> ReadAsync(SyncScope scope, ulong since, ulong upper, int take, CancellationToken cancellationToken = default)
    {
        var rows = new Dictionary<Guid, SyncChangeRow>();

        if (scope.Permissions.Contains(Permissions.CashBoxesUse))
        {
            var query = Filtered(db.CashBoxes.AsNoTracking().Where(box => box.HolderUserId == scope.UserId), since, upper, scope);
            var boxes = await query.OrderBy(box => box.RowVersion).Take(take).ToListAsync(cancellationToken);
            var projected = await projector.BoxesAsync(boxes, cancellationToken);
            foreach (var (box, data) in boxes.Zip(projected))
            {
                rows[box.Id] = new SyncChangeRow(SyncEntities.CashBox, box.Id, box.SiteId, box.RowVersion, data);
            }
        }

        if (scope.Permissions.Contains(Permissions.CashBoxesManage))
        {
            var open = Filtered(db.CashBoxes.AsNoTracking().Where(box => box.Status == CashBoxStatus.Open), since, upper, scope);
            var openBoxes = await open.OrderBy(box => box.RowVersion).Take(take).ToListAsync(cancellationToken);
            var overview = await OverviewAsync(openBoxes, cancellationToken);
            foreach (var (box, data) in openBoxes.Zip(overview))
            {
                rows.TryAdd(box.Id, new SyncChangeRow(SyncEntities.CashBox, box.Id, box.SiteId, box.RowVersion, data));
            }

            // Une caisse qui vient de passer Closed disparait de l'aperçu de la direction (ses enfants suivent par cascade locale).
            var closed = Filtered(db.CashBoxes.AsNoTracking().Where(box => box.Status == CashBoxStatus.Closed), since, upper, scope);
            var closedBoxes = await closed.OrderBy(box => box.RowVersion).Take(take).ToListAsync(cancellationToken);
            foreach (var box in closedBoxes)
            {
                rows.TryAdd(box.Id, new SyncChangeRow(SyncEntities.CashBox, box.Id, box.SiteId, box.RowVersion, null));
            }
        }

        return rows.Values.OrderBy(row => row.Version).Take(take).ToList();
    }

    private static IQueryable<CashBox> Filtered(IQueryable<CashBox> query, ulong since, ulong upper, SyncScope scope)
    {
        query = query.Where(box => box.RowVersion > since && box.RowVersion < upper);
        return scope.SiteFilter is { } siteId ? query.Where(box => box.SiteId == siteId) : query;
    }

    private async Task<List<CashBoxOverviewSyncData>> OverviewAsync(IReadOnlyCollection<CashBox> boxes, CancellationToken cancellationToken)
    {
        if (boxes.Count == 0)
        {
            return [];
        }

        var siteIds = boxes.Select(box => box.SiteId).Distinct().ToList();
        var sites = await db.Sites.AsNoTracking().Where(site => siteIds.Contains(site.Id))
            .Select(site => new { site.Id, site.Code, site.Name, site.NameAr })
            .ToDictionaryAsync(site => site.Id, cancellationToken);
        var names = await directory.GetNamesAsync(boxes.Select(box => (Guid?)box.HolderUserId).OfType<Guid>(), cancellationToken);

        return boxes.Select(box =>
        {
            var site = sites[box.SiteId];
            return new CashBoxOverviewSyncData(
                box.Id, box.Number, box.SiteId, site.Code, site.Name, site.NameAr, box.HolderUserId,
                names.GetValueOrDefault(box.HolderUserId, string.Empty), box.Status, box.Version);
        }).ToList();
    }
}

/// <summary>
/// Remises : le titulaire reçoit celles de ses caisses (alimentations et restitutions) ; la direction reçoit seulement les
/// <b>alimentations</b> des caisses <b>ouvertes</b> qu'elle gère (ADR 0026). Jamais de pierre tombale (aucune suppression).
/// </summary>
public sealed class CashTransferSyncSource(ApplicationDbContext db, CashProjector projector) : ISyncSource
{
    public async Task<IReadOnlyList<SyncChangeRow>> ReadAsync(SyncScope scope, ulong since, ulong upper, int take, CancellationToken cancellationToken = default)
    {
        var rows = new Dictionary<Guid, SyncChangeRow>();

        if (scope.Permissions.Contains(Permissions.CashBoxesUse))
        {
            var mine = db.CashTransfers.AsNoTracking()
                .Where(transfer => transfer.RowVersion > since && transfer.RowVersion < upper
                    && db.CashBoxes.Any(box => box.Id == transfer.CashBoxId && box.HolderUserId == scope.UserId));
            if (scope.SiteFilter is { } siteId)
            {
                mine = mine.Where(transfer => transfer.SiteId == siteId);
            }

            await AddAsync(rows, mine, take, cancellationToken);
        }

        if (scope.Permissions.Contains(Permissions.CashBoxesManage))
        {
            var sent = db.CashTransfers.AsNoTracking()
                .Where(transfer => transfer.Kind == CashTransferKind.Funding && transfer.RowVersion > since && transfer.RowVersion < upper
                    && db.CashBoxes.Any(box => box.Id == transfer.CashBoxId && box.Status == CashBoxStatus.Open));
            if (scope.SiteFilter is { } siteId)
            {
                sent = sent.Where(transfer => transfer.SiteId == siteId);
            }

            await AddAsync(rows, sent, take, cancellationToken, skipExisting: true);
        }

        return rows.Values.OrderBy(row => row.Version).Take(take).ToList();
    }

    private async Task AddAsync(
        Dictionary<Guid, SyncChangeRow> rows, IQueryable<CashTransfer> query, int take, CancellationToken cancellationToken, bool skipExisting = false)
    {
        var transfers = await query.OrderBy(transfer => transfer.RowVersion).Take(take).ToListAsync(cancellationToken);
        if (transfers.Count == 0)
        {
            return;
        }

        var projected = await projector.TransfersAsync(transfers, cancellationToken);
        foreach (var (transfer, data) in transfers.Zip(projected))
        {
            var row = new SyncChangeRow(SyncEntities.CashTransfer, transfer.Id, transfer.SiteId, transfer.RowVersion, data);
            if (skipExisting)
            {
                rows.TryAdd(transfer.Id, row);
            }
            else
            {
                rows[transfer.Id] = row;
            }
        }
    }
}

/// <summary>
/// Depenses : le titulaire seulement. Forme de synchronisation (contrat §7) : <see cref="CashExpenseResponse"/> sans la marque
/// <c>PossibleDuplicate</c> (calculee en comparant toutes les depenses du titulaire, couteux a refaire ligne a ligne hors ligne) ni historique.
/// </summary>
public sealed class CashExpenseSyncSource(ApplicationDbContext db, CashProjector projector) : ISyncSource
{
    public async Task<IReadOnlyList<SyncChangeRow>> ReadAsync(SyncScope scope, ulong since, ulong upper, int take, CancellationToken cancellationToken = default)
    {
        if (!scope.Permissions.Contains(Permissions.CashBoxesUse))
        {
            return [];
        }

        var query = db.CashExpenses.AsNoTracking()
            .Where(expense => expense.RowVersion > since && expense.RowVersion < upper
                && db.CashBoxes.Any(box => box.Id == expense.CashBoxId && box.HolderUserId == scope.UserId));
        if (scope.SiteFilter is { } siteId)
        {
            query = query.Where(expense => expense.SiteId == siteId);
        }

        var expenses = await query.OrderBy(expense => expense.RowVersion).Take(take).ToListAsync(cancellationToken);
        if (expenses.Count == 0)
        {
            return [];
        }

        // Forme de synchronisation (contrat §7) : sans la marque « Doublon possible » (calculee entre toutes les caisses, couteuse a refaire hors ligne).
        var projected = (await projector.ExpensesAsync(expenses, cancellationToken))
            .Select(data => data with { Marks = data.Marks.Where(mark => mark != CashExpenseMark.PossibleDuplicate).ToList() });
        return expenses.Zip(projected, (expense, data) => new SyncChangeRow(SyncEntities.CashExpense, expense.Id, expense.SiteId, expense.RowVersion, data)).ToList();
    }
}

/// <summary>Justificatifs de depense : le titulaire seulement, avec pierre tombale au retrait (ADR 0025).</summary>
public sealed class CashPhotoSyncSource(ApplicationDbContext db) : ISyncSource
{
    public async Task<IReadOnlyList<SyncChangeRow>> ReadAsync(SyncScope scope, ulong since, ulong upper, int take, CancellationToken cancellationToken = default)
    {
        if (!scope.Permissions.Contains(Permissions.CashBoxesUse))
        {
            return [];
        }

        var query = db.Photos.AsNoTracking().IgnoreQueryFilters([QueryFilterNames.SoftDelete])
            .Where(photo => photo.CashExpenseId != null && photo.RowVersion > since && photo.RowVersion < upper)
            .Join(
                db.CashExpenses.AsNoTracking(), photo => photo.CashExpenseId, expense => expense.Id,
                (photo, expense) => new { Photo = photo, expense.CashBoxId })
            .Where(row => db.CashBoxes.Any(box => box.Id == row.CashBoxId && box.HolderUserId == scope.UserId));
        if (scope.SiteFilter is { } siteId)
        {
            query = query.Where(row => row.Photo.SiteId == siteId);
        }

        var rows = await query.OrderBy(row => row.Photo.RowVersion).Take(take).ToListAsync(cancellationToken);
        return rows.Select(row => new SyncChangeRow(
            SyncEntities.CashPhoto, row.Photo.Id, row.Photo.SiteId, row.Photo.RowVersion,
            row.Photo.IsDeleted
                ? null
                : new CashPhotoResponse(
                    row.Photo.Id, row.Photo.ClientId, row.Photo.CashExpenseId!.Value, row.CashBoxId, row.Photo.SiteId, row.Photo.TakenAt,
                    row.Photo.ContentType, row.Photo.SizeBytes, row.Photo.ContentStatus, row.Photo.Version, row.Photo.CreatedAt))).ToList();
    }
}
