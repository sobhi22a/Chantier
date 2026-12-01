using Ardalis.Specification;
using Chantier.Core.Abstractions;
using Chantier.Core.DTOs.Materials;
using Chantier.Core.Entities.Common;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Sites;
using Chantier.Core.Specifications.Materials;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Materials;

/// <summary>
/// Commandes (une par demande, lignes d'un bon BC-nnn) : enregistrement idempotent par <c>clientId</c>, seul ou groupe, modification avec la version lue,
/// annulation sans livraison. <b>Tout se passe sous le verrou des demandes</b> (comme valider ou recevoir) et dans une transaction ; le numero du bon est pris
/// dans cette transaction (aucun doublon ni trou, meme en parallele). Le statut et le recu de la demande ne sont jamais ecrits ici
/// mais par <see cref="IRequestRecalculator"/>. Le prix, le montant et le n° de bon de commande ne sortent que par <see cref="CommercialProjection"/> ;
/// les modifications commerciales ont leur propre evenement (<c>OrderCommercialEdited</c>), jamais montre sans <c>Prices.View</c>.
/// </summary>
public sealed class OrderService(
    ApplicationDbContext db,
    IRepositoryBase<Site> sites,
    IRepositoryBase<Supplier> suppliers,
    IRepositoryBase<MaterialRequest> requests,
    IRequestRecalculator recalculator,
    IRequestEventWriter events,
    RequestProjector projector,
    ISiteNumbering numbering,
    ICurrentUser currentUser,
    IUserPermissions permissions,
    IOptions<MaterialsOptions> options,
    TimeProvider time) : IOrderService
{
    /// <summary>Lignes d'un bon au plus : la taille d'une page de « A commander ».</summary>
    private const int MaxLinesPerOrder = 50;

    private MaterialsOptions Rules => options.Value;

    public async Task<RequestCreationResult> CreateAsync(Guid siteId, Guid requestId, CreateOrderDto dto, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.OrdersCreate, cancellationToken);
        await CheckPricesAsync([("unitPrice", dto.UnitPrice)], cancellationToken);

        if (dto.ClientId == Guid.Empty)
        {
            throw new Core.Exceptions.ValidationException("clientId", "L'identifiant client est invalide.");
        }

        try
        {
            return await NumberedAsync([requestId], () => CreateLockedAsync(siteId, requestId, dto, cancellationToken), cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            // Deux envois du meme clientId en parallele (sur une autre demande) ou deux commandes actives : l'index unique tranche.
            db.ChangeTracker.Clear();
            if (dto.ClientId is { } clientId && await db.MaterialOrders.AsNoTracking().FirstOrDefaultAsync(order => order.SiteId == siteId && order.ClientId == clientId, cancellationToken) is { } winner
                && winner.RequestId == requestId)
            {
                return new RequestCreationResult(await DetailAsync(await LoadRequestAsync(siteId, requestId, cancellationToken), cancellationToken), Created: false);
            }

            throw new DomainRuleException(ErrorCodes.CommandeExistante, "Cette demande est déjà commandée.");
        }
    }

    private async Task<RequestCreationResult> CreateLockedAsync(Guid siteId, Guid requestId, CreateOrderDto dto, CancellationToken cancellationToken)
    {
        var request = await LoadRequestAsync(siteId, requestId, cancellationToken);

        // Renvoi du meme clientId : meme commande, aucun effet.
        if (dto.ClientId is { } clientId
            && await db.MaterialOrders.AsNoTracking().FirstOrDefaultAsync(order => order.SiteId == siteId && order.ClientId == clientId, cancellationToken) is { } known)
        {
            if (known.RequestId != requestId)
            {
                throw new Core.Exceptions.ValidationException("clientId", "Cet identifiant client est déjà utilisé.");
            }

            return new RequestCreationResult(await DetailAsync(request, cancellationToken), Created: false);
        }

        if (await db.MaterialOrders.AnyAsync(order => order.RequestId == requestId && order.CancelledAt == null, cancellationToken))
        {
            throw new DomainRuleException(ErrorCodes.CommandeExistante, "Cette demande est déjà commandée.");
        }

        if (request.Status != RequestStatus.Validated)
        {
            throw new DomainRuleException(ErrorCodes.TransitionInterdite, "Seule une demande validée peut être commandée.");
        }

        var validated = OrderRules.Validate(dto.Fields, Rules, AlgeriaDate.Today(time));
        await EnsureSupplierAsync(validated.SupplierId, cancellationToken);
        await EnsureSiteWritableAsync(siteId, cancellationToken);
        var quote = Quote(request, await ProductsAsync([request], cancellationToken), dto.UnitPrice);
        if (quote.Blocker is { } blocker)
        {
            throw new DomainRuleException(blocker, BlockerMessage(blocker));
        }

        // Une demande commandee seule a son propre bon.
        var purchaseOrder = await NewPurchaseOrderAsync(siteId, clientId: null, validated, cancellationToken);
        AddLine(purchaseOrder, request, dto.ClientId, validated, quote);
        await SaveLinesAsync([request], cancellationToken);

        return new RequestCreationResult(await DetailAsync(request, cancellationToken), Created: true);
    }

    // --- Commande groupee ---

    public async Task<PurchaseOrderCreationResult> CreatePurchaseOrderAsync(Guid siteId, CreatePurchaseOrderDto dto, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.OrdersCreate, cancellationToken);
        var requestIds = ValidateLines(dto);
        await CheckPricesAsync(dto.Lines.Select((line, index) => ($"lines[{index}].unitPrice", line.UnitPrice)), cancellationToken);

        try
        {
            return await NumberedAsync(requestIds, () => CreateGroupLockedAsync(siteId, requestIds, dto, cancellationToken), cancellationToken);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            // Deux envois du meme clientId en parallele sur d'autres demandes : l'index unique tranche.
            db.ChangeTracker.Clear();
            if (await FindReplayAsync(siteId, dto.ClientId!.Value, requestIds, cancellationToken) is { } winner)
            {
                return new PurchaseOrderCreationResult(winner, Created: false);
            }

            throw new DomainRuleException(ErrorCodes.CommandeExistante, "Une de ces demandes est déjà commandée.");
        }
    }

    /// <summary>Forme du bon : <c>clientId</c> obligatoire, 1 a 50 demandes distinctes. Renvoie les demandes dans l'ordre ou elles seront verrouillees.</summary>
    private static List<Guid> ValidateLines(CreatePurchaseOrderDto dto)
    {
        if (dto.ClientId is null || dto.ClientId == Guid.Empty)
        {
            throw new Core.Exceptions.ValidationException("clientId", "L'identifiant client est obligatoire.");
        }

        if (dto.Lines.Count is 0 or > MaxLinesPerOrder)
        {
            throw new Core.Exceptions.ValidationException("lines", $"Un bon de commande porte sur 1 à {MaxLinesPerOrder} demandes.");
        }

        var requestIds = dto.Lines.Select(line => line.RequestId ?? Guid.Empty).Distinct().Order().ToList();
        if (requestIds.Count != dto.Lines.Count || requestIds.Contains(Guid.Empty))
        {
            throw new Core.Exceptions.ValidationException("lines", "Chaque ligne désigne une demande, une seule fois.");
        }

        return requestIds;
    }

    private async Task<PurchaseOrderCreationResult> CreateGroupLockedAsync(Guid siteId, List<Guid> requestIds, CreatePurchaseOrderDto dto, CancellationToken cancellationToken)
    {
        if (await FindReplayAsync(siteId, dto.ClientId!.Value, requestIds, cancellationToken) is { } known)
        {
            return new PurchaseOrderCreationResult(known, Created: false);
        }

        var common = OrderRules.Validate(dto.Fields, Rules, AlgeriaDate.Today(time));
        await EnsureSupplierAsync(common.SupplierId, cancellationToken);
        await EnsureSiteWritableAsync(siteId, cancellationToken);

        var found = await db.MaterialRequests
            .Where(request => request.SiteId == siteId && requestIds.Contains(request.Id))
            .ToDictionaryAsync(request => request.Id, cancellationToken);
        var alreadyOrdered = await db.MaterialOrders
            .Where(order => requestIds.Contains(order.RequestId) && order.CancelledAt == null)
            .Select(order => order.RequestId)
            .ToListAsync(cancellationToken);

        var products = await ProductsAsync(found.Values, cancellationToken);
        var typed = dto.Lines.ToDictionary(line => line.RequestId!.Value, line => line.UnitPrice);
        var quotes = found.Values.ToDictionary(request => request.Id, request => Quote(request, products, typed[request.Id]));

        // Tout ou rien : toutes les demandes refusees sont listees, rien n'est ecrit et aucun numero n'est pris.
        var refused = new Dictionary<string, string[]>();
        foreach (var line in dto.Lines)
        {
            var requestId = line.RequestId!.Value;
            var code = !found.TryGetValue(requestId, out var candidate) ? ErrorCodes.Introuvable
                : alreadyOrdered.Contains(requestId) ? ErrorCodes.CommandeExistante
                : candidate.Status != RequestStatus.Validated ? ErrorCodes.TransitionInterdite
                : quotes[requestId].Blocker is { } blocker ? blocker
                : line.ExpectedAmount is { } expected && expected != quotes[requestId].Amount ? ErrorCodes.PrixModifie
                : null;
            if (code is not null)
            {
                refused[requestId.ToString()] = [code];
            }
        }

        if (refused.Count > 0)
        {
            throw new DomainRuleException(refused.Values.First()[0], "Aucune demande n'a été commandée.") { Errors = refused };
        }

        var purchaseOrder = await NewPurchaseOrderAsync(siteId, dto.ClientId, common, cancellationToken);
        var ordered = new List<MaterialRequest>(dto.Lines.Count);
        foreach (var line in dto.Lines)
        {
            var request = found[line.RequestId!.Value];
            AddLine(purchaseOrder, request, clientId: null, common, quotes[request.Id]);
            ordered.Add(request);
        }

        await SaveLinesAsync(ordered, cancellationToken);

        return new PurchaseOrderCreationResult(await PurchaseOrderResponseAsync(purchaseOrder, cancellationToken), Created: true);
    }

    private async Task<PurchaseOrderResponse?> FindReplayAsync(Guid siteId, Guid clientId, List<Guid> requestIds, CancellationToken cancellationToken)
    {
        var known = await db.PurchaseOrders.AsNoTracking()
            .FirstOrDefaultAsync(order => order.SiteId == siteId && order.ClientId == clientId, cancellationToken);
        if (known is null)
        {
            return null;
        }

        var lines = await db.MaterialOrders.AsNoTracking().Where(order => order.PurchaseOrderId == known.Id).Select(order => order.RequestId).ToListAsync(cancellationToken);
        if (!lines.ToHashSet().SetEquals(requestIds))
        {
            throw new Core.Exceptions.ValidationException("clientId", "Cet identifiant client est déjà utilisé.");
        }

        return await PurchaseOrderResponseAsync(known, cancellationToken);
    }

    private async Task<PurchaseOrderResponse> PurchaseOrderResponseAsync(PurchaseOrder purchaseOrder, CancellationToken cancellationToken)
    {
        var lines = await (
                from order in db.MaterialOrders.AsNoTracking()
                join request in db.MaterialRequests.AsNoTracking() on order.RequestId equals request.Id
                where order.PurchaseOrderId == purchaseOrder.Id
                orderby request.Number
                select new PurchaseOrderLineResponse(request.Id, request.Number))
            .ToListAsync(cancellationToken);
        var supplier = await suppliers.GetByIdAsync(purchaseOrder.SupplierId, cancellationToken);
        return new PurchaseOrderResponse(purchaseOrder.Id, purchaseOrder.Number, purchaseOrder.SupplierId, supplier?.Name, purchaseOrder.OrderDate, lines);
    }

    public async Task<PurchaseOrderDetailResponse> GetPurchaseOrderAsync(Guid siteId, Guid purchaseOrderId, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.RequestsView, cancellationToken);
        var purchaseOrder = await db.PurchaseOrders.AsNoTracking()
            .FirstOrDefaultAsync(order => order.SiteId == siteId && order.Id == purchaseOrderId, cancellationToken) ?? throw new NotFoundException();
        var site = await sites.GetByIdAsync(siteId, cancellationToken) ?? throw new NotFoundException();
        var supplier = await suppliers.GetByIdAsync(purchaseOrder.SupplierId, cancellationToken);
        var rows = await db.MaterialRequests.AsNoTracking()
            .Where(request => request.SiteId == siteId && db.MaterialOrders.Any(order =>
                order.PurchaseOrderId == purchaseOrderId && order.RequestId == request.Id && order.CancelledAt == null))
            .OrderBy(request => request.Number)
            .ThenBy(request => request.LineNumber)
            .ToListAsync(cancellationToken);

        var canViewPrices = await permissions.HasAsync(Permissions.PricesView, cancellationToken);
        var lines = await projector.ToResponsesAsync(rows, includeSiteCode: true, canViewPrices, cancellationToken);
        var phone = await permissions.HasAsync(Permissions.SupplierPhoneView, cancellationToken) ? supplier?.Phone : null;

        return new PurchaseOrderDetailResponse(
            purchaseOrder.Id, purchaseOrder.Number, purchaseOrder.OrderDate, purchaseOrder.SupplierId, supplier?.Name, phone,
            site.Id, site.Code, site.Name, site.NameAr, lines)
        {
            Commercial = CommercialProjection.ForPurchaseOrder(lines.Select(line => line.Order?.Commercial?.Amount).ToList(), canViewPrices),
        };
    }

    public async Task<IReadOnlyList<LastSupplierResponse>> LastSuppliersAsync(IReadOnlyCollection<Guid> productIds, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.OrdersCreate, cancellationToken);
        if (productIds.Count > MaxLinesPerOrder)
        {
            throw new Core.Exceptions.ValidationException("productId", $"{MaxLinesPerOrder} produits au plus.");
        }

        var userId = currentUser.Id ?? throw new NotFoundException();
        var allSites = await permissions.HasAsync(Permissions.AllSitesView, cancellationToken);
        var mySites = db.SiteMembers.Where(member => member.UserId == userId).Select(member => member.SiteId);
        var wanted = productIds.Distinct().ToList();

        var rows = await db.Products.AsNoTracking()
            .Where(product => wanted.Contains(product.Id))
            .Select(product => new
            {
                product.Id,
                SupplierId = (
                    from order in db.MaterialOrders
                    join request in db.MaterialRequests on order.RequestId equals request.Id
                    join supplier in db.Suppliers on order.SupplierId equals supplier.Id
                    where request.ProductId == product.Id && order.CancelledAt == null && supplier.IsActive
                        && (allSites || mySites.Contains(order.SiteId))
                    orderby order.OrderDate descending, order.CreatedAt descending
                    select (Guid?)order.SupplierId).FirstOrDefault(),
            })
            .ToListAsync(cancellationToken);

        return rows.Where(row => row.SupplierId is not null).Select(row => new LastSupplierResponse(row.Id, row.SupplierId!.Value)).ToList();
    }

    public async Task<MaterialRequestDetailResponse> UpdateAsync(Guid siteId, Guid requestId, UpdateOrderDto dto, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.OrdersUpdate, cancellationToken);
        await CheckPricesAsync([("unitPrice", dto.UnitPrice)], cancellationToken);
        return await LockedAsync(requestId, () => UpdateLockedAsync(siteId, requestId, dto, cancellationToken), cancellationToken);
    }

    private async Task<MaterialRequestDetailResponse> UpdateLockedAsync(Guid siteId, Guid requestId, UpdateOrderDto dto, CancellationToken cancellationToken)
    {
        var request = await LoadRequestAsync(siteId, requestId, cancellationToken);
        var order = await ActiveOrderAsync(requestId, cancellationToken) ?? throw new NotFoundException();

        if (!BasicEntity.TryParseVersion(dto.Version, out var version))
        {
            throw new Core.Exceptions.ValidationException("version", "La version est invalide.");
        }

        if (version != order.RowVersion)
        {
            throw new ConflictException(await DetailAsync(request, cancellationToken));
        }

        // Tant que la demande n'est pas livree : modifier une commande d'une demande livree n'a plus de sens.
        if (request.Status is not (RequestStatus.Ordered or RequestStatus.PartiallyDelivered))
        {
            throw new DomainRuleException(ErrorCodes.TransitionInterdite, "La commande ne se modifie plus : la demande est livrée.");
        }

        var validated = OrderRules.Validate(dto.Changes.ApplyTo(order.CurrentFields()), Rules, AlgeriaDate.Today(time));
        if (validated.SupplierId != order.SupplierId)
        {
            await EnsureSupplierAsync(validated.SupplierId, cancellationToken);
        }

        if (validated.SupplierId != order.SupplierId)
        {
            await ChangePurchaseOrderSupplierAsync(order, validated.SupplierId, cancellationToken);
        }

        var (general, otherCommercial) = order.ApplyEdit(validated);
        var priceChange = dto.UnitPrice is { } newPrice ? order.ChangePrice(newPrice, request.Ordered) : null;
        List<FieldChange> commercial = priceChange is null ? [.. otherCommercial] : [priceChange, .. otherCommercial];
        if (general.Count == 0 && commercial.Count == 0)
        {
            return await DetailAsync(request, cancellationToken);
        }

        await EnsureSiteWritableAsync(siteId, cancellationToken);

        if (general.Count > 0)
        {
            events.Add(request, MaterialEventType.OrderEdited, RequestActionContext.Api, changes: general);
        }

        if (commercial.Count > 0)
        {
            events.Add(request, MaterialEventType.OrderCommercialEdited, RequestActionContext.Api, changes: commercial);
        }

        await db.SaveChangesAsync(cancellationToken);

        // Un nouveau prix change le montant de chaque livraison (cache) : un seul ecrivain, le recalcul.
        if (priceChange is not null)
        {
            await recalculator.RecomputeAsync(request, RecalculationTriggers.DeliveryEdited, null, RequestActionContext.Api, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
        }

        return await DetailAsync(request, cancellationToken);
    }

    public async Task<MaterialRequestDetailResponse> CancelAsync(Guid siteId, Guid requestId, string? reasonCode, string? reasonNote, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.OrdersCancel, cancellationToken);
        var note = ReasonRules.Validate(ReasonKind.OrderCancellation, reasonCode, reasonNote, Rules);
        return await LockedAsync(requestId, () => CancelLockedAsync(siteId, requestId, reasonCode!, note, cancellationToken), cancellationToken);
    }

    private async Task<MaterialRequestDetailResponse> CancelLockedAsync(Guid siteId, Guid requestId, string reasonCode, string? note, CancellationToken cancellationToken)
    {
        var request = await LoadRequestAsync(siteId, requestId, cancellationToken);
        var order = await ActiveOrderAsync(requestId, cancellationToken);

        if (order is null)
        {
            // Deux appuis : la commande deja annulee (la demande est redevenue validee) rend l'etat courant sans rien ecrire.
            if (request.Status == RequestStatus.Validated && await db.MaterialOrders.AnyAsync(candidate => candidate.RequestId == requestId, cancellationToken))
            {
                return await DetailAsync(request, cancellationToken);
            }

            throw new NotFoundException();
        }

        if (request.Status != RequestStatus.Ordered
            || await db.Deliveries.AnyAsync(delivery => delivery.RequestId == requestId && delivery.Status == DeliveryStatus.Recorded, cancellationToken))
        {
            throw new DomainRuleException(ErrorCodes.TransitionInterdite, "Une livraison est enregistrée : la commande ne s'annule plus.");
        }

        await EnsureSiteWritableAsync(siteId, cancellationToken);

        order.Cancel(reasonCode, note, currentUser.Id ?? throw new NotFoundException(), time.GetUtcNow());
        var from = request.Status;
        request.CancelOrder();
        events.Add(request, MaterialEventType.OrderCancelled, RequestActionContext.Api, from, request.Status, reasonCode, note);
        await db.SaveChangesAsync(cancellationToken);

        return await DetailAsync(request, cancellationToken);
    }

    // --- Prix ---

    /// <summary>Prix qu'une demande prendrait (celui saisi, sinon celui de la fiche produit), ou le motif qui empeche de la commander.</summary>
    private sealed record PriceQuote(OrderPrice? Price, decimal? ProductUnitPrice, decimal? Amount, string? Blocker);

    private static PriceQuote Quote(MaterialRequest request, IReadOnlyDictionary<Guid, Product> products, decimal? typed = null)
    {
        static PriceQuote Blocked(string code) => new(null, null, null, code);

        if (request.ProductId is not { } productId || !products.TryGetValue(productId, out var product))
        {
            return Blocked(ErrorCodes.ProduitHorsCatalogue);
        }

        // Le prix de la fiche reste obligatoire : un prix saisi le remplace pour cette commande, dans la meme unite.
        if (ProductPricing.For(product, request.Unit) is not { } sheet)
        {
            return Blocked(ErrorCodes.PrixProduitManquant);
        }

        var price = typed is { } value ? sheet with { UnitPrice = value } : sheet;
        if (price.AmountFor(request.Ordered) is not { } amount)
        {
            return Blocked(ErrorCodes.PrixProduitManquant);
        }

        return amount > Money.MaxAmount ? Blocked(ErrorCodes.QuantiteInvalide) : new PriceQuote(price, sheet.UnitPrice, amount, null);
    }

    /// <summary>Un prix saisi demande de voir les prix (403 sinon) et les memes bornes qu'un prix de fiche (400 sur son champ).</summary>
    private async Task CheckPricesAsync(IEnumerable<(string Field, decimal? Price)> prices, CancellationToken cancellationToken)
    {
        var typed = prices.Where(item => item.Price is not null).ToList();
        if (typed.Count == 0)
        {
            return;
        }

        await RequireAsync(Permissions.PricesView, cancellationToken);

        var errors = new ErrorCollector();
        foreach (var (field, _) in typed.Where(item => !OrderRules.IsValidUnitPrice(item.Price!.Value)))
        {
            errors.Add(field, OrderRules.UnitPriceMessage);
        }

        errors.ThrowIfAny();
    }

    private static string BlockerMessage(string code) => code == ErrorCodes.ProduitHorsCatalogue
        ? "Ajoutez ce produit au catalogue avec son prix avant de le commander."
        : "Le produit n'a pas de prix : saisissez-le sur sa fiche.";

    private async Task<Dictionary<Guid, Product>> ProductsAsync(IEnumerable<MaterialRequest> wanted, CancellationToken cancellationToken)
    {
        var ids = wanted.Select(request => request.ProductId).OfType<Guid>().Distinct().ToList();
        return await db.Products.AsNoTracking().Where(product => ids.Contains(product.Id)).ToDictionaryAsync(product => product.Id, cancellationToken);
    }

    public async Task<OrderPreviewResponse> PreviewAsync(IReadOnlyList<OrderPreviewLineDto> lines, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.OrdersCreate, cancellationToken);
        var wanted = lines.Select(line => line.RequestId ?? Guid.Empty).Distinct().ToList();
        if (lines.Count is 0 or > MaxLinesPerOrder || wanted.Count != lines.Count || wanted.Contains(Guid.Empty))
        {
            throw new Core.Exceptions.ValidationException("lines", $"1 à {MaxLinesPerOrder} demandes, chacune une seule fois.");
        }

        await CheckPricesAsync(lines.Select((line, index) => ($"lines[{index}].unitPrice", line.UnitPrice)), cancellationToken);
        var typed = lines.ToDictionary(line => line.RequestId!.Value, line => line.UnitPrice);

        // Seulement les chantiers visibles : une demande d'un autre chantier est « introuvable ».
        var userId = currentUser.Id ?? throw new NotFoundException();
        var allSites = await permissions.HasAsync(Permissions.AllSitesView, cancellationToken);
        var mySites = db.SiteMembers.Where(member => member.UserId == userId).Select(member => member.SiteId);
        var found = await db.MaterialRequests.AsNoTracking()
            .Where(request => wanted.Contains(request.Id) && (allSites || mySites.Contains(request.SiteId)))
            .ToDictionaryAsync(request => request.Id, cancellationToken);
        var ordered = await db.MaterialOrders
            .Where(order => wanted.Contains(order.RequestId) && order.CancelledAt == null)
            .Select(order => order.RequestId)
            .ToListAsync(cancellationToken);
        var products = await ProductsAsync(found.Values, cancellationToken);
        var canViewPrices = await permissions.HasAsync(Permissions.PricesView, cancellationToken);

        var amounts = new List<decimal?>(wanted.Count);
        var quoted = new List<OrderPreviewLineResponse>(wanted.Count);
        foreach (var requestId in wanted)
        {
            if (!found.TryGetValue(requestId, out var request))
            {
                amounts.Add(null);
                quoted.Add(new OrderPreviewLineResponse(requestId, null) { Blocker = ErrorCodes.Introuvable });
                continue;
            }

            var quote = Quote(request, products, typed[requestId]);
            var blocker = ordered.Contains(requestId) ? ErrorCodes.CommandeExistante
                : request.Status != RequestStatus.Validated ? ErrorCodes.TransitionInterdite
                : quote.Blocker;
            var amount = blocker is null ? quote.Amount : null;
            amounts.Add(amount);
            quoted.Add(new OrderPreviewLineResponse(requestId, request.ProductId)
            {
                Blocker = blocker,
                Commercial = CommercialProjection.ForPreviewLine(quote.Price, quote.ProductUnitPrice, amount, canViewPrices),
            });
        }

        return new OrderPreviewResponse(quoted) { Commercial = CommercialProjection.ForPurchaseOrder(amounts, canViewPrices) };
    }

    // --- Outils ---

    /// <summary>
    /// Transaction avec les demandes verrouillees (toujours dans l'ordre recu). Si une ligne a change entre sa lecture et son ecriture, <b>toute</b> la
    /// transaction est annulee puis rejouee : le numero de bon pris est rendu avec elle, il n'y a donc ni trou ni double increment.
    /// </summary>
    private Task<T> NumberedAsync<T>(IReadOnlyList<Guid> requestIds, Func<Task<T>> body, CancellationToken cancellationToken)
        => MaterialLocks.RetryAsync(db, () => DbTransactions.RunAsync(db, async () =>
        {
            foreach (var requestId in requestIds)
            {
                await AppLocks.AcquireAsync(db, MaterialLocks.Request(requestId), cancellationToken);
            }

            return await body();
        }, cancellationToken));

    private async Task<PurchaseOrder> NewPurchaseOrderAsync(Guid siteId, Guid? clientId, ValidatedOrderFields fields, CancellationToken cancellationToken)
    {
        // Le compteur du chantier reste verrouille jusqu'a la fin de la transaction : deux commandes simultanees se suivent.
        var number = await numbering.NextAsync(siteId, NumberPrefixes.PurchaseOrder, cancellationToken);
        var purchaseOrder = PurchaseOrder.Create(siteId, number, clientId, fields.SupplierId, fields.OrderDate);
        db.PurchaseOrders.Add(purchaseOrder);
        return purchaseOrder;
    }

    private void AddLine(PurchaseOrder purchaseOrder, MaterialRequest request, Guid? clientId, ValidatedOrderFields fields, PriceQuote quote)
    {
        var price = quote.Price!;
        db.MaterialOrders.Add(MaterialOrder.Create(purchaseOrder, request.Id, clientId, fields, request.Ordered, price));

        var from = request.Status;
        request.PlaceOrder();
        events.Add(
            request, MaterialEventType.Ordered, RequestActionContext.Api, from, request.Status,
            changes:
            [
                new FieldChange(OrderFieldNames.OrderNumber, null, purchaseOrder.Number),
                new FieldChange(OrderFieldNames.SupplierId, null, fields.SupplierId.ToString()),
            ]);

        // Prix different de la fiche : trace (qui, quand, de combien), dans un evenement jamais montre sans Prices.View.
        if (price.UnitPrice != quote.ProductUnitPrice)
        {
            events.Add(
                request, MaterialEventType.OrderCommercialEdited, RequestActionContext.Api,
                changes:
                [
                    new FieldChange(OrderFieldNames.UnitPrice, MaterialOrder.PriceText(quote.ProductUnitPrice), MaterialOrder.PriceText(price.UnitPrice)),
                ]);
        }
    }

    private async Task SaveLinesAsync(IReadOnlyList<MaterialRequest> ordered, CancellationToken cancellationToken)
    {
        await db.SaveChangesAsync(cancellationToken);

        // Des livraisons deja retenues (recues avant la commande) sont prises en compte tout de suite : Ordered, puis eventuellement Livree (deux evenements).
        foreach (var request in ordered)
        {
            await recalculator.RecomputeAsync(request, RecalculationTriggers.OrderPlaced, null, RequestActionContext.Api, cancellationToken);
        }

        await db.SaveChangesAsync(cancellationToken);
    }

    /// <summary>Un bon n'a qu'un fournisseur : il ne change que si le bon ne porte aucune autre commande active.</summary>
    private async Task ChangePurchaseOrderSupplierAsync(MaterialOrder order, Guid supplierId, CancellationToken cancellationToken)
    {
        if (order.PurchaseOrderId is not { } purchaseOrderId)
        {
            return;
        }

        if (await db.MaterialOrders.AnyAsync(
                other => other.PurchaseOrderId == purchaseOrderId && other.Id != order.Id && other.CancelledAt == null, cancellationToken))
        {
            throw new DomainRuleException(
                ErrorCodes.BonDeCommandePartage,
                "Ce bon de commande regroupe d'autres demandes : annulez la commande de cette demande, puis commandez-la chez l'autre fournisseur.");
        }

        var purchaseOrder = await db.PurchaseOrders.SingleAsync(candidate => candidate.Id == purchaseOrderId, cancellationToken);
        purchaseOrder.ChangeSupplier(supplierId);
    }

    /// <summary>Transaction, verrou de la demande, puis le corps rejoue si une ligne a change entre sa lecture et son ecriture.</summary>
    private async Task<T> LockedAsync<T>(Guid requestId, Func<Task<T>> body, CancellationToken cancellationToken)
        => await DbTransactions.RunAsync(db, async () =>
        {
            await AppLocks.AcquireAsync(db, MaterialLocks.Request(requestId), cancellationToken);
            return await MaterialLocks.RetryAsync(db, body);
        }, cancellationToken);

    private async Task<MaterialRequest> LoadRequestAsync(Guid siteId, Guid requestId, CancellationToken cancellationToken)
        => await requests.FirstOrDefaultAsync(new RequestBySiteAndIdSpecification(siteId, requestId), cancellationToken) ?? throw new NotFoundException();

    private Task<MaterialOrder?> ActiveOrderAsync(Guid requestId, CancellationToken cancellationToken)
        => db.MaterialOrders.FirstOrDefaultAsync(order => order.RequestId == requestId && order.CancelledAt == null, cancellationToken);

    private async Task EnsureSupplierAsync(Guid supplierId, CancellationToken cancellationToken)
    {
        var supplier = await suppliers.GetByIdAsync(supplierId, cancellationToken)
            ?? throw new Core.Exceptions.ValidationException("supplierId", "Ce fournisseur n'existe pas.");
        if (!supplier.IsActive)
        {
            throw new DomainRuleException(ErrorCodes.FournisseurInactif, "Ce fournisseur est désactivé : il ne peut plus recevoir de commande.");
        }
    }

    private async Task EnsureSiteWritableAsync(Guid siteId, CancellationToken cancellationToken)
    {
        var site = await sites.GetByIdAsync(siteId, cancellationToken) ?? throw new NotFoundException();
        site.EnsureWritable();
    }

    private async Task RequireAsync(string permission, CancellationToken cancellationToken)
    {
        if (!await permissions.HasAsync(permission, cancellationToken))
        {
            throw new ForbiddenException();
        }
    }

    private async Task<MaterialRequestDetailResponse> DetailAsync(MaterialRequest request, CancellationToken cancellationToken)
        => await projector.ToDetailAsync(
            request,
            includeSiteCode: true,
            includeCommercial: await permissions.HasAsync(Permissions.PricesView, cancellationToken),
            cancellationToken);
}
