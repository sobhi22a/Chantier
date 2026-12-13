using System.Buffers.Text;
using System.Globalization;
using System.Text;
using Ardalis.Specification;
using Chantier.Core.Abstractions;
using Chantier.Core.DTOs.Sites;
using Chantier.Core.Entities.Common;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Exceptions;
using Chantier.Core.Paging;
using Chantier.Core.Sites;
using Chantier.Core.Specifications.Sites;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Sites;

/// <summary>
/// Zones d'un chantier. Toujours lues par (chantier, identifiant). Creation idempotente par (chantier, <c>clientId</c>) :
/// un renvoi retourne la meme zone sans effet de bord (regle 6). Un chantier archive est en lecture seule.
/// </summary>
public sealed class ZoneService(
    IRepositoryBase<Zone> zones,
    IRepositoryBase<Site> sites,
    ApplicationDbContext db,
    IOptions<ZoneOptions> options,
    ICurrentUser currentUser,
    IUserDirectory directory,
    TimeProvider time) : IZoneService
{
    private const int MaxStructureZones = 1000;

    private ZoneOptions Rules => options.Value;

    public async Task<CursorPage<ZoneResponse>> ListAsync(Guid siteId, ZoneListQuery query, CancellationToken cancellationToken = default)
    {
        if (query.PageSize is < 1 or > PagingRules.MaxPageSize)
        {
            throw new Core.Exceptions.ValidationException("pageSize", $"La taille de page doit être comprise entre 1 et {PagingRules.MaxPageSize}.");
        }

        var skip = DecodeCursor(query.Cursor);

        // Une ligne de plus que la page : sa presence dit s'il y a une suite.
        var rows = await zones.ListAsync(
            new ZonesBySiteSpecification(siteId, query.Block, query.Search, query.IncludeArchived, skip, query.PageSize + 1),
            cancellationToken);

        var hasMore = rows.Count > query.PageSize;
        var page = hasMore ? rows.Take(query.PageSize).ToList() : rows;
        var items = await ToResponsesAsync(page, cancellationToken);
        return new CursorPage<ZoneResponse>(items, hasMore ? EncodeCursor(skip + query.PageSize) : null);
    }

    public async Task<ZoneResponse> GetAsync(Guid siteId, Guid zoneId, CancellationToken cancellationToken = default)
        => await ToResponseAsync(await LoadAsync(siteId, zoneId, cancellationToken), cancellationToken);

    public async Task<ZoneCreationResult> CreateAsync(Guid siteId, CreateZoneDto dto, CancellationToken cancellationToken = default)
    {
        // Renvoi du meme clientId : meme ressource, aucun effet (meme si le chantier a ete archive depuis).
        if (dto.ClientId is { } clientId && clientId != Guid.Empty
            && await zones.FirstOrDefaultAsync(new ZoneByClientIdSpecification(siteId, clientId), cancellationToken) is { } existing)
        {
            return new ZoneCreationResult(await ToResponseAsync(existing, cancellationToken), Created: false);
        }

        var site = await sites.GetByIdAsync(siteId, cancellationToken) ?? throw new NotFoundException();
        site.EnsureWritable();

        var roomType = await RoomTypeCatalog.ResolveAsync(db, dto.Data.RoomType, null, cancellationToken);
        var zone = Zone.Create(siteId, dto with { Data = dto.Data with { RoomType = roomType } }, Rules);

        if (await IsPositionTakenAsync(zone.SiteId, zone.Block, zone.Elevation, zone.RoomType, zone.RoomNumber, zone.RoomLabel, zone.ParentId, null, cancellationToken))
        {
            // Le meme clientId a pu etre traite entre-temps par une requete parallele (renvoi) : meme ressource, pas d'erreur.
            return await ResolveRaceAsync(siteId, dto.ClientId, cancellationToken);
        }

        try
        {
            await zones.AddAsync(zone, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            db.Entry(zone).State = EntityState.Detached;
            return await ResolveRaceAsync(siteId, dto.ClientId, cancellationToken);
        }

        return new ZoneCreationResult(await ToResponseAsync(zone, cancellationToken), Created: true);
    }

    public async Task<ZoneStructureResult> CreateStructureAsync(Guid siteId, ZoneStructureDto dto, CancellationToken cancellationToken = default)
    {
        // Renvoi du meme clientId : la structure existe deja, rien n'est recree.
        if (dto.ClientId is { } clientId && clientId != Guid.Empty
            && await zones.AnyAsync(new ZoneByClientIdSpecification(siteId, clientId), cancellationToken))
        {
            return new ZoneStructureResult([], Created: false);
        }

        ValidateLevels(dto);
        var site = await sites.GetByIdAsync(siteId, cancellationToken) ?? throw new NotFoundException();
        site.EnsureWritable();

        var all = new List<Zone>();
        Guid? pendingClientId = dto.ClientId == Guid.Empty ? null : dto.ClientId;
        Guid? NextClientId()
        {
            var id = pendingClientId;
            pendingClientId = null;
            return id;
        }

        var parent = await ResolveStructureParentAsync(siteId, dto, NextClientId, all, cancellationToken);
        var siblings = await SiblingsAsync(siteId, parent, cancellationToken);

        var parents = new List<Zone> { parent };
        var depth = 0;
        foreach (var group in LevelGroups(dto.Levels))
        {
            var next = new List<Zone>();
            foreach (var level in group)
            {
                var roomType = await RoomTypeCatalog.ResolveAsync(db, level.RoomType, null, cancellationToken);
                foreach (var container in parents)
                {
                    for (var index = 0; index < level.Count; index++)
                    {
                        // Cote calculee ici, par le serveur (decimal) ; sans cote propre, la zone reprend celle de son parent.
                        var elevation = level.ElevationStart is { } start ? start + ((level.ElevationStep ?? 0m) * index) : container.Elevation;
                        var input = new ZoneInput(container.Block, elevation, roomType, (level.StartNumber ?? 1) + index, null, level.Area);
                        var zone = Zone.Create(siteId, new CreateZoneDto(NextClientId(), null, input), Rules, container);
                        if (depth == 0 && siblings.Any(existing => Same(existing, zone)))
                        {
                            throw ZoneAlreadyExists();
                        }

                        next.Add(zone);
                    }
                }
            }

            all.AddRange(next);
            parents = next;
            depth++;
        }

        try
        {
            await zones.AddRangeAsync(all, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            foreach (var zone in all)
            {
                db.Entry(zone).State = EntityState.Detached;
            }

            if (dto.ClientId is { } id && await zones.AnyAsync(new ZoneByClientIdSpecification(siteId, id), cancellationToken))
            {
                return new ZoneStructureResult([], Created: false);
            }

            throw ZoneAlreadyExists();
        }

        return new ZoneStructureResult(await ToResponsesAsync(all, cancellationToken), Created: true);
    }

    /// <summary>Zone sous laquelle la structure est creee : le parent donne, ou le bloc nomme (cree s'il n'existe pas encore).</summary>
    private async Task<Zone> ResolveStructureParentAsync(Guid siteId, ZoneStructureDto dto, Func<Guid?> nextClientId, List<Zone> created, CancellationToken cancellationToken)
    {
        if (dto.ParentId is { } parentId)
        {
            var parent = await LoadAsync(siteId, parentId, cancellationToken);
            if (parent.IsArchived)
            {
                throw new DomainRuleException(ErrorCodes.ZoneArchivee, "La zone est archivée : on ne peut pas y ajouter de sous-zones.");
            }

            var parentOf = (await zones.ListAsync(new ChildZonesBySiteSpecification(siteId), cancellationToken)).ToDictionary(zone => zone.Id, zone => zone.ParentId);
            var depth = 1;
            for (var current = parent.ParentId; current is { } id; current = parentOf.GetValueOrDefault(id))
            {
                depth++;
            }

            if (depth + LevelGroups(dto.Levels).Count > Zone.MaxDepth)
            {
                throw new Core.Exceptions.ValidationException("levels", $"La hiérarchie compte {Zone.MaxDepth} niveaux au maximum.");
            }

            return parent;
        }

        var block = string.IsNullOrWhiteSpace(dto.Block) ? null : dto.Block.Trim();
        if (block is null || block.Length > 50)
        {
            throw new Core.Exceptions.ValidationException("block", block is null ? "Le bloc est obligatoire." : "Trop long (50 caractères au maximum).");
        }

        var root = await zones.FirstOrDefaultAsync(new BlockRootZoneSpecification(siteId, block), cancellationToken);
        if (root is not null)
        {
            return root;
        }

        root = Zone.Create(siteId, new CreateZoneDto(nextClientId(), null, new ZoneInput(block, null, null, null, null, null)), Rules);
        created.Add(root);
        return root;
    }

    /// <summary>Sous-zones actives deja presentes sous <paramref name="parent"/> (aucune si le parent vient d'etre cree).</summary>
    private async Task<List<Zone>> SiblingsAsync(Guid siteId, Zone parent, CancellationToken cancellationToken)
        => (await zones.ListAsync(new ChildZonesBySiteSpecification(siteId), cancellationToken))
            .Where(zone => zone.ParentId == parent.Id && !zone.IsArchived)
            .ToList();

    private static bool Same(Zone left, Zone right)
        => left.Elevation == right.Elevation && left.RoomType == right.RoomType && left.RoomNumber == right.RoomNumber && left.RoomLabel == right.RoomLabel;

    /// <summary>Niveaux regroupes par profondeur : un niveau « au meme niveau que le precedent » rejoint le groupe du precedent.</summary>
    private static List<List<ZoneLevelDto>> LevelGroups(IReadOnlyList<ZoneLevelDto> levels)
    {
        var groups = new List<List<ZoneLevelDto>>();
        foreach (var level in levels)
        {
            if (level.SameLevelAsPrevious && groups.Count > 0)
            {
                groups[^1].Add(level);
            }
            else
            {
                groups.Add([level]);
            }
        }

        return groups;
    }

    private static void ValidateLevels(ZoneStructureDto dto)
    {
        var groups = LevelGroups(dto.Levels);
        if (dto.Levels.Count < 1 || groups.Count > 4 || dto.Levels.Count > 12)
        {
            throw new Core.Exceptions.ValidationException("levels", "Une structure compte de 1 à 4 niveaux (12 types de zones au plus).");
        }

        if (dto.Levels[0].SameLevelAsPrevious)
        {
            throw new Core.Exceptions.ValidationException("levels", "Le premier niveau ne peut pas être au même niveau que le précédent.");
        }

        long total = 0;
        long perParent = 1;
        foreach (var group in groups)
        {
            foreach (var level in group)
            {
                if (level.Count is < 1 or > 200)
                {
                    throw new Core.Exceptions.ValidationException("levels", "Chaque niveau compte de 1 à 200 zones.");
                }

                if (string.IsNullOrWhiteSpace(level.RoomType))
                {
                    throw new Core.Exceptions.ValidationException("levels", "Le type de local de chaque niveau est obligatoire.");
                }
            }

            // Zones creees dans chaque parent : la somme des zones des niveaux voisins ; la suite se place dans chacune d'elles.
            var perContainer = group.Sum(level => (long)level.Count);
            perParent *= perContainer;
            total += perParent;
            if (total > MaxStructureZones)
            {
                throw new Core.Exceptions.ValidationException("levels", $"Une structure compte {MaxStructureZones} zones au maximum.");
            }
        }
    }

    public async Task<ZoneStructureResult> DuplicateAsync(Guid siteId, Guid zoneId, ZoneDuplicateDto dto, CancellationToken cancellationToken = default)
    {
        if (dto.ClientId is { } clientId && clientId != Guid.Empty
            && await zones.AnyAsync(new ZoneByClientIdSpecification(siteId, clientId), cancellationToken))
        {
            return new ZoneStructureResult([], Created: false);
        }

        var source = await LoadAsync(siteId, zoneId, cancellationToken);
        if (source.IsArchived)
        {
            throw new DomainRuleException(ErrorCodes.ZoneArchivee, "La zone est archivée : on ne peut pas la copier.");
        }

        await EnsureSiteWritableAsync(siteId, cancellationToken);

        var isBlock = source.ParentId is null;
        var count = dto.Count ?? 1;
        if (count is < 1 or > 50 || (isBlock && count != 1))
        {
            throw new Core.Exceptions.ValidationException("count", isBlock ? "Un bloc se copie une fois à la fois." : "On copie de 1 à 50 fois.");
        }

        string? blockName = null;
        if (isBlock)
        {
            blockName = string.IsNullOrWhiteSpace(dto.Block) ? null : dto.Block.Trim();
            if (blockName is null || blockName.Length > 50)
            {
                throw new Core.Exceptions.ValidationException("block", blockName is null ? "Le nom du nouveau bloc est obligatoire." : "Trop long (50 caractères au maximum).");
            }

            if (await zones.AnyAsync(new BlockRootZoneSpecification(siteId, blockName), cancellationToken))
            {
                throw ZoneAlreadyExists();
            }
        }

        // Contenu actif de la zone, parent avant enfants.
        var all = await zones.ListAsync(new ChildZonesBySiteSpecification(siteId), cancellationToken);
        var byParent = all.Where(zone => !zone.IsArchived).ToLookup(zone => zone.ParentId!.Value);
        var content = new List<Zone>();
        var queue = new Queue<Zone>();
        queue.Enqueue(source);
        while (queue.Count > 0)
        {
            var current = queue.Dequeue();
            foreach (var child in byParent[current.Id])
            {
                content.Add(child);
                queue.Enqueue(child);
            }
        }

        if ((long)count * (content.Count + 1) > MaxStructureZones)
        {
            throw new Core.Exceptions.ValidationException("count", $"Une copie compte {MaxStructureZones} zones au maximum.");
        }

        var parent = isBlock ? null : await LoadAsync(siteId, source.ParentId!.Value, cancellationToken);
        var firstNumber = source.RoomNumber is null
            ? (int?)null
            : all.Where(zone => zone.ParentId == source.ParentId && !zone.IsArchived && zone.RoomType == source.RoomType && zone.RoomNumber != null)
                .Select(zone => zone.RoomNumber!.Value)
                .DefaultIfEmpty(source.RoomNumber.Value)
                .Max() + 1;

        Guid? pendingClientId = dto.ClientId == Guid.Empty ? null : dto.ClientId;
        Guid? NextClientId()
        {
            var id = pendingClientId;
            pendingClientId = null;
            return id;
        }

        decimal? Elevation(Zone from) => dto.Elevation is { } wanted && from.Elevation == source.Elevation ? wanted : from.Elevation;

        var created = new List<Zone>();
        for (var copy = 0; copy < count; copy++)
        {
            var root = Zone.Create(
                siteId,
                new CreateZoneDto(NextClientId(), null, new ZoneInput(blockName ?? source.Block, Elevation(source), source.RoomType, source.RoomNumber is null ? null : firstNumber + copy, source.RoomLabel, source.Area)),
                Rules,
                parent);
            created.Add(root);

            var copies = new Dictionary<Guid, Zone> { [source.Id] = root };
            foreach (var original in content)
            {
                var clone = Zone.Create(
                    siteId,
                    new CreateZoneDto(NextClientId(), null, new ZoneInput(root.Block, Elevation(original), original.RoomType, original.RoomNumber, original.RoomLabel, original.Area)),
                    Rules,
                    copies[original.ParentId!.Value]);
                copies[original.Id] = clone;
                created.Add(clone);
            }
        }

        if (!isBlock && all.Where(zone => zone.ParentId == source.ParentId && !zone.IsArchived).Any(existing => Same(existing, created[0])))
        {
            throw ZoneAlreadyExists();
        }

        try
        {
            await zones.AddRangeAsync(created, cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            foreach (var zone in created)
            {
                db.Entry(zone).State = EntityState.Detached;
            }

            if (dto.ClientId is { } id && await zones.AnyAsync(new ZoneByClientIdSpecification(siteId, id), cancellationToken))
            {
                return new ZoneStructureResult([], Created: false);
            }

            throw ZoneAlreadyExists();
        }

        return new ZoneStructureResult(await ToResponsesAsync(created, cancellationToken), Created: true);
    }

    public async Task DeleteAsync(Guid siteId, Guid zoneId, CancellationToken cancellationToken = default)
    {
        var zone = await LoadAsync(siteId, zoneId, cancellationToken);
        await EnsureSiteWritableAsync(siteId, cancellationToken);

        // La zone et tout ce qu'elle contient, archive ou non.
        var doomed = new List<Zone> { zone };
        doomed.AddRange(await DescendantsAsync(siteId, zone.Id, cancellationToken));
        var ids = doomed.Select(item => item.Id).ToList();

        // « Avant de commencer a travailler » : plus rien ne doit se rapporter a la zone ni a son contenu.
        var used = await db.WorkTasks.AnyAsync(task => ids.Contains(task.ZoneId), cancellationToken)
            || await db.MaterialRequests.AnyAsync(request => request.ZoneId != null && ids.Contains(request.ZoneId.Value), cancellationToken);
        if (used)
        {
            throw new DomainRuleException(ErrorCodes.ZoneUtilisee, "Cette zone est déjà utilisée par une tâche ou une demande : archivez-la plutôt que la supprimer.");
        }

        await zones.DeleteRangeAsync(doomed, cancellationToken);
    }

    public async Task<ZoneResponse> UpdateAsync(Guid siteId, Guid zoneId, UpdateZoneDto dto, CancellationToken cancellationToken = default)
    {
        var zone = await LoadAsync(siteId, zoneId, cancellationToken);
        await EnsureVersionAsync(zone, dto.Version, cancellationToken);
        await EnsureSiteWritableAsync(siteId, cancellationToken);

        var roomType = await RoomTypeCatalog.ResolveAsync(db, dto.Data.RoomType, zone.RoomType, cancellationToken);

        // Sous un parent, le bloc est celui du parent : il ne se change qu'en renommant le bloc racine, qui entraine ses sous-zones.
        var data = zone.ParentId is null ? dto.Data : dto.Data with { Block = zone.Block };
        var input = Zone.Normalize(data with { RoomType = roomType }, Rules);
        await EnsurePositionFreeAsync(siteId, input, zone.ParentId, zone.Id, cancellationToken);
        var blockChanged = input.Block != zone.Block;
        zone.Update(input, Rules);
        if (blockChanged)
        {
            foreach (var descendant in await DescendantsAsync(siteId, zone.Id, cancellationToken))
            {
                descendant.FollowBlock(input.Block);
            }
        }

        try
        {
            await zones.UpdateAsync(zone, cancellationToken);
        }
        catch (DbUpdateConcurrencyException)
        {
            await db.Entry(zone).ReloadAsync(cancellationToken);
            throw new ConflictException(await ToResponseAsync(zone, cancellationToken));
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            throw ZoneAlreadyExists();
        }

        return await ToResponseAsync(zone, cancellationToken);
    }

    public async Task<ZoneResponse> ArchiveAsync(Guid siteId, Guid zoneId, CancellationToken cancellationToken = default)
    {
        var zone = await LoadAsync(siteId, zoneId, cancellationToken);
        await EnsureSiteWritableAsync(siteId, cancellationToken);
        if (!zone.IsArchived)
        {
            // Archiver une zone archive tout ce qu'elle contient, au meme instant (la restauration retrouve ainsi le meme lot).
            var by = currentUser.Id ?? throw new NotFoundException();
            var at = time.GetUtcNow();
            zone.Archive(by, at);
            foreach (var descendant in await DescendantsAsync(siteId, zone.Id, cancellationToken))
            {
                descendant.Archive(by, at);
            }

            await zones.UpdateAsync(zone, cancellationToken);
        }

        return await ToResponseAsync(zone, cancellationToken);
    }

    public async Task<ZoneResponse> RestoreAsync(Guid siteId, Guid zoneId, CancellationToken cancellationToken = default)
    {
        var zone = await LoadAsync(siteId, zoneId, cancellationToken);
        await EnsureSiteWritableAsync(siteId, cancellationToken);
        if (zone.IsArchived)
        {
            // Une zone identique a pu etre creee depuis l'archivage : la restauration se heurte alors a ZONE_EXISTANTE.
            var archivedAt = zone.ArchivedAt;
            var restored = new List<Zone> { zone };
            if (zone.ParentId is { } parentId && (await LoadAsync(siteId, parentId, cancellationToken)).IsArchived)
            {
                throw new DomainRuleException(ErrorCodes.ZoneArchivee, "La zone qui contient celle-ci est archivée : restaurez-la d'abord.");
            }

            restored.AddRange((await DescendantsAsync(siteId, zone.Id, cancellationToken)).Where(descendant => descendant.ArchivedAt == archivedAt));
            foreach (var item in restored)
            {
                await EnsurePositionFreeAsync(item, item.Id, cancellationToken);
                item.Restore();
            }

            try
            {
                await zones.UpdateAsync(zone, cancellationToken);
            }
            catch (DbUpdateException exception) when (exception.IsUniqueViolation())
            {
                throw ZoneAlreadyExists();
            }
        }

        return await ToResponseAsync(zone, cancellationToken);
    }

    private async Task<Zone> LoadAsync(Guid siteId, Guid zoneId, CancellationToken cancellationToken)
        => await zones.FirstOrDefaultAsync(new ZoneBySiteAndIdSpecification(siteId, zoneId), cancellationToken) ?? throw new NotFoundException();

    private async Task EnsureSiteWritableAsync(Guid siteId, CancellationToken cancellationToken)
    {
        var site = await sites.GetByIdAsync(siteId, cancellationToken) ?? throw new NotFoundException();
        site.EnsureWritable();
    }

    private Task EnsurePositionFreeAsync(Zone zone, Guid? exceptZoneId, CancellationToken cancellationToken)
        => EnsurePositionFreeAsync(zone.SiteId, new ZoneInput(zone.Block, zone.Elevation, zone.RoomType, zone.RoomNumber, zone.RoomLabel), zone.ParentId, exceptZoneId, cancellationToken);

    private async Task EnsurePositionFreeAsync(Guid siteId, ZoneInput input, Guid? parentId, Guid? exceptZoneId, CancellationToken cancellationToken)
    {
        if (await IsPositionTakenAsync(siteId, input.Block, input.Elevation, input.RoomType, input.RoomNumber, input.RoomLabel, parentId, exceptZoneId, cancellationToken))
        {
            throw ZoneAlreadyExists();
        }
    }

    private Task<bool> IsPositionTakenAsync(Guid siteId, string block, decimal? elevation, string? roomType, int? roomNumber, string? roomLabel, Guid? parentId, Guid? exceptZoneId, CancellationToken cancellationToken)
        => zones.AnyAsync(new ZoneByPositionSpecification(siteId, block, elevation, roomType, roomNumber, roomLabel, parentId, exceptZoneId), cancellationToken);

    /// <summary>Toutes les zones contenues, a tous les niveaux, sous <paramref name="rootId"/> (archivees comprises).</summary>
    private async Task<List<Zone>> DescendantsAsync(Guid siteId, Guid rootId, CancellationToken cancellationToken)
    {
        var byParent = (await zones.ListAsync(new ChildZonesBySiteSpecification(siteId), cancellationToken)).ToLookup(zone => zone.ParentId!.Value);
        var result = new List<Zone>();
        var queue = new Queue<Guid>();
        queue.Enqueue(rootId);
        while (queue.Count > 0)
        {
            foreach (var child in byParent[queue.Dequeue()])
            {
                result.Add(child);
                queue.Enqueue(child.Id);
            }
        }

        return result;
    }

    /// <summary>
    /// Une creation a rencontre une zone identique. Si c'est la meme saisie renvoyee en parallele (meme <c>clientId</c>),
    /// c'est un renvoi : on rend la zone deja creee. Sinon la position est prise par une autre saisie : <c>ZONE_EXISTANTE</c>.
    /// </summary>
    private async Task<ZoneCreationResult> ResolveRaceAsync(Guid siteId, Guid? clientId, CancellationToken cancellationToken)
    {
        if (clientId is { } id
            && await zones.FirstOrDefaultAsync(new ZoneByClientIdSpecification(siteId, id), cancellationToken) is { } existing)
        {
            return new ZoneCreationResult(await ToResponseAsync(existing, cancellationToken), Created: false);
        }

        throw ZoneAlreadyExists();
    }

    private async Task EnsureVersionAsync(Zone zone, string version, CancellationToken cancellationToken)
    {
        if (!BasicEntity.TryParseVersion(version, out var parsed))
        {
            throw new Core.Exceptions.ValidationException("version", "La version est invalide.");
        }

        if (parsed != zone.RowVersion)
        {
            throw new ConflictException(await ToResponseAsync(zone, cancellationToken));
        }
    }

    private static DomainRuleException ZoneAlreadyExists()
        => new(ErrorCodes.ZoneExistante, "Une zone identique existe déjà sur ce chantier.");

    private async Task<ZoneResponse> ToResponseAsync(Zone zone, CancellationToken cancellationToken)
        => (await ToResponsesAsync([zone], cancellationToken))[0];

    private async Task<List<ZoneResponse>> ToResponsesAsync(IReadOnlyCollection<Zone> rows, CancellationToken cancellationToken)
    {
        var names = await directory.GetNamesAsync(rows.SelectMany(ZoneResponse.AuditUsers), cancellationToken);
        return rows.Select(zone => ZoneResponse.From(zone, names)).ToList();
    }

    private static string EncodeCursor(int skip)
        => Base64Url.EncodeToString(Encoding.UTF8.GetBytes("o:" + skip.ToString(CultureInfo.InvariantCulture)));

    private static int DecodeCursor(string? cursor)
    {
        if (string.IsNullOrWhiteSpace(cursor))
        {
            return 0;
        }

        try
        {
            var text = Encoding.UTF8.GetString(Base64Url.DecodeFromChars(cursor));
            if (text.StartsWith("o:", StringComparison.Ordinal)
                && int.TryParse(text.AsSpan(2), NumberStyles.None, CultureInfo.InvariantCulture, out var skip))
            {
                return skip;
            }
        }
        catch (FormatException)
        {
            // Curseur illisible : traite plus bas.
        }

        throw new Core.Exceptions.ValidationException("cursor", "Le curseur est illisible.", ErrorCodes.CurseurInvalide);
    }
}
