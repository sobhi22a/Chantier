using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Materials;
using Chantier.Infrastructure.Persistence;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using static Chantier.IntegrationTests.Support.DeliveriesTestKit;
using static Chantier.IntegrationTests.Support.MaterialsTestKit;
using static Chantier.IntegrationTests.Support.RequestsTestKit;

namespace Chantier.IntegrationTests.Materials;

/// <summary>
/// Bons de commande (ADR 0018) : un numero BC-nnn par chantier, un seul bon pour les demandes commandees ensemble, tout ou rien, idempotence,
/// numeros distincts en parallele et unicite garantie par la base. Chaque test prend un chantier neuf : ses numeros commencent a BC-001.
/// </summary>
[TestFixture]
public class PurchaseOrderTests : DeliveryFixtureBase
{
    private static string PurchaseOrdersUrl(Guid siteId) => $"/api/v1/sites/{siteId}/purchase-orders";

    private Dictionary<string, object?> GroupBody(IEnumerable<Guid> requestIds, Guid? clientId = null, Guid? supplierId = null, decimal? expectedAmount = null) => new()
    {
        ["clientId"] = clientId ?? Guid.NewGuid(),
        ["supplierId"] = supplierId ?? SupplierId,
        ["orderDate"] = Iso(Factory.Today()),
        ["expectedDeliveryDate"] = null,
        ["purchaseOrderNumber"] = null,
        ["note"] = null,
        ["lines"] = requestIds.Select(id => new { requestId = id, expectedAmount }).ToArray(),
    };

    private async Task<List<Guid>> ValidatedManyAsync(Guid siteId, int count)
    {
        var ids = new List<Guid>();
        for (var index = 0; index < count; index++)
        {
            ids.Add(await ValidatedAsync(100m + index, siteId: siteId));
        }

        return ids;
    }

    private async Task<JsonElement> CreatedAsync(Guid siteId, params Guid[] requestIds)
    {
        var response = await Achats.PostAsync(PurchaseOrdersUrl(siteId), GroupBody(requestIds));
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
        return await response.JsonAsync();
    }

    private static string? OrderNumberOf(JsonElement request) => request.GetProperty("order").GetProperty("number").GetString();

    [Test]
    public async Task Requests_ordered_together_share_one_numbered_purchase_order()
    {
        var site = (await NewSiteAsync()).Id;
        var ids = await ValidatedManyAsync(site, 3);

        var order = await CreatedAsync(site, [.. ids]);

        Assert.Multiple(() =>
        {
            Assert.That(order.GetProperty("number").GetString(), Is.EqualTo("BC-001"));
            Assert.That(order.GetProperty("supplierId").GetGuid(), Is.EqualTo(SupplierId));
            Assert.That(order.GetProperty("lines").EnumerateArray().Select(line => line.GetProperty("requestId").GetGuid()), Is.EquivalentTo(ids));
            Assert.That(order.TryGetProperty("commercial", out _), Is.False, "le bon ne porte aucun prix");
        });

        foreach (var id in ids)
        {
            var request = await ReadRequestAsync(id, siteId: site);
            Assert.Multiple(() =>
            {
                Assert.That(request.StatusOf(), Is.EqualTo("Ordered"));
                Assert.That(OrderNumberOf(request), Is.EqualTo("BC-001"));
                Assert.That(request.GetProperty("order").GetProperty("commercial").GetProperty("unitPrice").GetDecimal(), Is.EqualTo(780m));
                Assert.That(request.GetProperty("history").GetRawText(), Does.Contain("\"orderNumber\"").And.Contain("BC-001"));
            });
        }
    }

    [Test]
    public async Task A_resent_client_id_returns_the_same_purchase_order_without_taking_a_number()
    {
        var site = (await NewSiteAsync()).Id;
        var ids = await ValidatedManyAsync(site, 3);
        var clientId = Guid.NewGuid();

        var first = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody(ids.Take(2), clientId));
        var again = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody(ids.Take(2), clientId));
        var otherLines = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([ids[2]], clientId));
        var next = await CreatedAsync(site, ids[2]);

        Assert.Multiple(async () =>
        {
            Assert.That(first.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(again.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That((await again.JsonAsync()).GetProperty("number").GetString(), Is.EqualTo("BC-001"));
            Assert.That(otherLines.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest), "un clientId ne sert qu'a un bon");
            Assert.That(next.GetProperty("number").GetString(), Is.EqualTo("BC-002"));
        });
    }

    [Test]
    public async Task One_refused_request_refuses_the_whole_purchase_order_and_takes_no_number()
    {
        var site = (await NewSiteAsync()).Id;
        var good = await ValidatedAsync(siteId: site);
        var ordered = await ValidatedAsync(siteId: site);
        await CreatedAsync(site, ordered);
        var notValidated = await Chef.NewRequestIdAsync(site, CementId, 50m, "sac");
        var unknown = Guid.NewGuid();

        var response = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([good, ordered, notValidated, unknown]));
        var problem = await response.JsonAsync();
        var errors = problem.GetProperty("errors");
        var goodAfterRefusal = await ReadRequestAsync(good, siteId: site);
        var next = await CreatedAsync(site, good);

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.UnprocessableEntity));
            Assert.That(errors.EnumerateObject().Count(), Is.EqualTo(3), "la demande correcte n'est pas listee");
            Assert.That(errors.GetProperty(ordered.ToString())[0].GetString(), Is.EqualTo("COMMANDE_EXISTANTE"));
            Assert.That(errors.GetProperty(notValidated.ToString())[0].GetString(), Is.EqualTo("TRANSITION_INTERDITE"));
            Assert.That(errors.GetProperty(unknown.ToString())[0].GetString(), Is.EqualTo("INTROUVABLE"));
            Assert.That(goodAfterRefusal.StatusOf(), Is.EqualTo("Validated"), "tout ou rien");
            Assert.That(next.GetProperty("number").GetString(), Is.EqualTo("BC-002"), "aucun numero consomme par le refus");
        });
    }

    [Test]
    public async Task Purchase_orders_created_at_the_same_time_get_distinct_consecutive_numbers()
    {
        const int Parallel = 16;
        var site = (await NewSiteAsync()).Id;
        var ids = await ValidatedManyAsync(site, Parallel);

        // Une moitie par la commande groupee, l'autre par la commande d'une demande : le meme compteur sert les deux.
        var responses = await Task.WhenAll(ids.Select((id, index) => index % 2 == 0
            ? Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([id]))
            : Achats.PostAsync(OrderUrl(site, id), OrderBody(SupplierId))));

        var numbers = new List<string?>();
        foreach (var id in ids)
        {
            numbers.Add(OrderNumberOf(await ReadRequestAsync(id, siteId: site)));
        }

        Assert.Multiple(() =>
        {
            Assert.That(responses.Select(response => response.StatusCode), Is.All.EqualTo(HttpStatusCode.Created));
            Assert.That(numbers, Is.EquivalentTo(Enumerable.Range(1, Parallel).Select(value => $"BC-{value:D3}")));
        });
    }

    [Test]
    public async Task Two_purchase_orders_for_the_same_request_at_the_same_time_create_only_one()
    {
        var site = (await NewSiteAsync()).Id;
        var shared = await ValidatedAsync(siteId: site);
        var first = await ValidatedAsync(siteId: site);
        var second = await ValidatedAsync(siteId: site);

        var responses = await Task.WhenAll(
            Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([shared, first])),
            Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([second, shared])));
        var statuses = responses.Select(response => response.StatusCode).Order().ToList();

        await using var scope = Factory.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
        var purchaseOrders = await db.PurchaseOrders.AsNoTracking().Where(order => order.SiteId == site).Select(order => order.Number).ToListAsync();

        Assert.Multiple(() =>
        {
            Assert.That(statuses, Is.EqualTo(new[] { HttpStatusCode.Created, HttpStatusCode.UnprocessableEntity }));
            Assert.That(purchaseOrders, Is.EqualTo(new[] { "BC-001" }));
        });
    }

    [Test]
    public async Task The_database_itself_refuses_a_duplicate_number_on_a_site_but_allows_it_on_another()
    {
        var site = (await NewSiteAsync()).Id;
        var other = (await NewSiteAsync()).Id;
        await CreatedAsync(site, await ValidatedAsync(siteId: site));
        var elsewhere = await CreatedAsync(other, await ValidatedAsync(siteId: other));

        await using var scope = Factory.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
        db.PurchaseOrders.Add(PurchaseOrder.Create(site, "BC-001", null, SupplierId, Factory.Today()));

        Assert.Multiple(() =>
        {
            Assert.That(elsewhere.GetProperty("number").GetString(), Is.EqualTo("BC-001"), "numerotation par chantier");
            var refusal = Assert.ThrowsAsync<DbUpdateException>(() => db.SaveChangesAsync());
            Assert.That(refusal!.InnerException!.Message, Does.Contain("IX_PurchaseOrders_SiteId_Number"));
        });
    }

    [Test]
    public async Task A_cancelled_order_keeps_its_number_and_the_new_order_takes_the_next_one()
    {
        var site = (await NewSiteAsync()).Id;
        var id = await ValidatedAsync(siteId: site);
        await CreatedAsync(site, id);

        var cancelled = await Achats.PostAsync($"{OrderUrl(site, id)}/cancel", new { reasonCode = "SupplierUnavailable" });
        await CreatedAsync(site, id);

        Assert.Multiple(async () =>
        {
            Assert.That(cancelled.StatusCode, Is.EqualTo(HttpStatusCode.OK), await cancelled.Content.ReadAsStringAsync());
            Assert.That(OrderNumberOf(await ReadRequestAsync(id, siteId: site)), Is.EqualTo("BC-002"));
        });
    }

    [Test]
    public async Task The_supplier_changes_only_when_the_purchase_order_has_a_single_request()
    {
        var site = (await NewSiteAsync()).Id;
        var otherSupplier = (await Admin.CreateSupplierAsync()).Id();
        var shared = await ValidatedManyAsync(site, 2);
        var alone = await ValidatedAsync(siteId: site);
        await CreatedAsync(site, [.. shared]);
        await CreatedAsync(site, alone);

        async Task<HttpResponseMessage> ChangeSupplierAsync(Guid id)
        {
            var version = (await ReadRequestAsync(id, siteId: site)).GetProperty("order").GetProperty("version").GetString();
            return await Achats.PutAsync(OrderUrl(site, id), new { version, supplierId = otherSupplier });
        }

        var refused = await ChangeSupplierAsync(shared[0]);
        var accepted = await ChangeSupplierAsync(alone);

        Assert.Multiple(async () =>
        {
            Assert.That(refused.StatusCode, Is.EqualTo(HttpStatusCode.UnprocessableEntity));
            Assert.That((await refused.JsonAsync()).GetProperty("code").GetString(), Is.EqualTo("BON_DE_COMMANDE_PARTAGE"));
            Assert.That(accepted.StatusCode, Is.EqualTo(HttpStatusCode.OK), await accepted.Content.ReadAsStringAsync());
            Assert.That(OrderNumberOf(await accepted.JsonAsync()), Is.EqualTo("BC-002"), "le bon garde son numero");
        });
    }

    [Test]
    public async Task The_site_sees_the_number_but_no_price_and_can_search_it()
    {
        var site = (await NewSiteAsync()).Id;
        var ids = await ValidatedManyAsync(site, 2);
        var untouched = await ValidatedAsync(siteId: site);
        await CreatedAsync(site, [.. ids]);

        var seenByChef = await ReadRequestAsync(ids[0], Chef, site);
        var found = await (await Chef.GetAsync($"/api/v1/requests?siteId={site}&q=bc-001")).JsonAsync();
        var foundIds = found.GetProperty("items").EnumerateArray().Select(item => item.Id()).ToList();

        Assert.Multiple(() =>
        {
            Assert.That(OrderNumberOf(seenByChef), Is.EqualTo("BC-001"));
            Assert.That(seenByChef.GetRawText(), Does.Not.Contain("commercial").And.Not.Contain("unitPrice"));
            Assert.That(foundIds, Is.EquivalentTo(ids));
            Assert.That(foundIds, Does.Not.Contain(untouched));
        });
    }

    [Test]
    public async Task Only_purchasers_create_purchase_orders_and_invalid_lines_are_refused()
    {
        var site = (await NewSiteAsync()).Id;
        var id = await ValidatedAsync(siteId: site);

        var chef = await Chef.PostAsync(PurchaseOrdersUrl(site), GroupBody([id]));
        var chefSuggestions = await Chef.GetAsync($"/api/v1/order-suggestions/suppliers?productId={CementId}");
        var empty = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([]));
        var twice = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([id, id]));
        var changedPrice = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([id], expectedAmount: 1m));

        Assert.Multiple(async () =>
        {
            Assert.That(chef.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(chefSuggestions.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(empty.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(twice.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(changedPrice.StatusCode, Is.EqualTo(HttpStatusCode.UnprocessableEntity));
            Assert.That((await changedPrice.JsonAsync()).GetProperty("errors").GetProperty(id.ToString())[0].GetString(), Is.EqualTo("PRIX_MODIFIE"));
        });
    }

    [Test]
    public async Task The_preview_gives_the_amounts_and_the_total_of_the_order_without_writing_anything()
    {
        var site = (await NewSiteAsync()).Id;
        var cement = await ValidatedAsync(100m, siteId: site);
        var sand = await ValidatedAsync(3m, "m3", siteId: site, productId: SandId);
        var free = (await (await Chef.PostAsync(RequestsUrl(site), RequestBody(null, 5m, "u", freeName: "Cales fictives"))).JsonAsync()).Id();
        await Conducteur.PostAsync($"{RequestUrl(site, free)}/approve");
        var unknown = Guid.NewGuid();
        const string Url = "/api/v1/order-suggestions/prices";
        object Lines(params Guid[] ids) => new { lines = ids.Select(id => new { requestId = id }).ToArray() };

        var preview = await (await Achats.PostAsync(Url, Lines(cement, sand, free, unknown))).JsonAsync();
        var forbidden = await Chef.PostAsync(Url, Lines(cement));
        var empty = await Achats.PostAsync(Url, Lines());
        var typed = await (await Achats.PostAsync(Url, new { lines = new[] { new { requestId = cement, unitPrice = 800m } } })).JsonAsync();
        var lines = preview.GetProperty("lines").EnumerateArray().ToDictionary(line => line.GetProperty("requestId").GetGuid());
        var statusAfter = (await ReadRequestAsync(cement, siteId: site)).StatusOf();
        var body = GroupBody([cement, sand]);
        body["lines"] = new[] { cement, sand }
            .Select(id => new { requestId = id, expectedAmount = lines[id].GetProperty("commercial").GetProperty("amount").GetDecimal() })
            .ToArray();
        var created = await (await Achats.PostAsync(PurchaseOrdersUrl(site), body)).JsonAsync();
        var order = await (await Achats.GetAsync($"{PurchaseOrdersUrl(site)}/{created.Id()}")).JsonAsync();

        Assert.Multiple(async () =>
        {
            Assert.That(lines[cement].GetProperty("commercial").GetProperty("amount").GetDecimal(), Is.EqualTo(78000m));
            Assert.That(lines[sand].GetProperty("commercial").GetProperty("priceUnit").GetString(), Is.EqualTo("m3"));
            Assert.That(lines[free].GetProperty("blocker").GetString(), Is.EqualTo("PRODUIT_HORS_CATALOGUE"));
            Assert.That(lines[unknown].GetProperty("blocker").GetString(), Is.EqualTo("INTROUVABLE"));
            Assert.That(preview.GetProperty("commercial").GetProperty("total").GetDecimal(), Is.EqualTo(80340m), "78 000 + 3 x 780");
            Assert.That(preview.GetProperty("commercial").GetProperty("unpricedLineCount").GetInt32(), Is.EqualTo(2));
            Assert.That(statusAfter, Is.EqualTo("Validated"), "rien n'est ecrit");
            Assert.That(typed.GetProperty("lines")[0].GetProperty("commercial").GetProperty("amount").GetDecimal(), Is.EqualTo(80000m), "100 sacs x 800 saisis");
            Assert.That(typed.GetProperty("lines")[0].GetProperty("commercial").GetProperty("productUnitPrice").GetDecimal(), Is.EqualTo(780m));
            Assert.That(typed.GetProperty("commercial").GetProperty("total").GetDecimal(), Is.EqualTo(80000m));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(empty.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(order.GetProperty("number").GetString(), Is.EqualTo("BC-001"), "l'apercu ne prend aucun numero");
            Assert.That(order.GetProperty("commercial").GetProperty("total").GetDecimal(), Is.EqualTo(80340m), "le total commande est celui de l'apercu");
        });
        Assert.That(await CodeOf(empty), Is.EqualTo("VALIDATION"));
    }

    [Test]
    public async Task The_last_supplier_of_a_product_is_suggested()
    {
        var site = (await NewSiteAsync()).Id;
        var latest = (await Admin.CreateSupplierAsync()).Id();
        await CreatedAsync(site, await ValidatedAsync(siteId: site));
        // L'horloge de test est figee : sans avance, les deux commandes (et celles des autres tests) sont ex aequo.
        Factory.Time.Advance(TimeSpan.FromMinutes(1));
        var response = await Achats.PostAsync(PurchaseOrdersUrl(site), GroupBody([await ValidatedAsync(siteId: site)], supplierId: latest));
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created));

        var suggestions = await (await Achats.GetAsync($"/api/v1/order-suggestions/suppliers?productId={CementId}&productId={SandId}")).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(suggestions.GetArrayLength(), Is.EqualTo(1), "le sable n'a jamais ete commande");
            Assert.That(suggestions[0].GetProperty("productId").GetGuid(), Is.EqualTo(CementId));
            Assert.That(suggestions[0].GetProperty("supplierId").GetGuid(), Is.EqualTo(latest));
        });
    }
}
