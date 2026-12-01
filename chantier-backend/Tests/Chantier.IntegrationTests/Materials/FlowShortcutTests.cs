using System.Net;
using System.Text.Json;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.DeliveriesTestKit;
using static Chantier.IntegrationTests.Support.MaterialsSyncKit;
using static Chantier.IntegrationTests.Support.RequestsTestKit;

namespace Chantier.IntegrationTests.Materials;

/// <summary>
/// ADR 0021 : demande validee d'office si son auteur a le droit de valider ; une livraison complete attend la reception par une personne ;
/// bon de commande lu en entier (impression, « Tout livre ») ; modeles de demande.
/// </summary>
[TestFixture]
public class FlowShortcutTests : DeliveryFixtureBase
{
    private const string Templates = "/api/v1/request-templates";

    private static IEnumerable<string> LastEvents(JsonElement request, int count) => request.HistoryTypes().TakeLast(count);

    [Test]
    public async Task A_request_is_approved_at_once_when_its_author_may_approve()
    {
        var site = (await NewSiteAsync()).Id;

        var own = await Conducteur.NewRequestIdAsync(site, CementId);
        var fromTheField = await Chef.NewRequestIdAsync(site, CementId, 10m);
        var group = await Conducteur.PostAsync($"/api/v1/sites/{site}/request-groups", new
        {
            clientId = Guid.NewGuid(),
            lines = new[]
            {
                new { productId = CementId, quantity = new { value = 20m, unit = "sac" }, neededBy = FutureDate() },
                new { productId = CementId, quantity = new { value = 30m, unit = "sac" }, neededBy = FutureDate() },
            },
        });

        var approved = await ReadRequestAsync(own, siteId: site);
        var waiting = await ReadRequestAsync(fromTheField, siteId: site);
        var lines = (await group.JsonAsync()).GetProperty("lines").EnumerateArray().ToList();

        Assert.Multiple(() =>
        {
            Assert.That(approved.StatusOf(), Is.EqualTo("Validated"));
            Assert.That(approved.HistoryTypes(), Is.EqualTo(new[] { "Created", "Approved" }));
            Assert.That(waiting.StatusOf(), Is.EqualTo("Requested"));
            Assert.That(group.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(lines.Select(line => line.StatusOf()), Is.All.EqualTo("Validated"));
        });
    }

    [Test]
    public async Task A_complete_delivery_waits_for_a_person_to_receive_the_request()
    {
        var site = (await NewSiteAsync()).Id;
        var id = await OrderedRequestAsync(100m, siteId: site);

        await DeliverAsync(id, 60m, "sac", site);
        var partial = await ReadRequestAsync(id, siteId: site);
        await DeliverAsync(id, 40m, "sac", site);
        var delivered = await ReadRequestAsync(id, siteId: site);
        var confirmed = await Chef.PostAsync($"{RequestUrl(site, id)}/receive");
        var received = await ReadRequestAsync(id, siteId: site);

        Assert.Multiple(() =>
        {
            Assert.That(partial.StatusOf(), Is.EqualTo("PartiallyDelivered"));
            Assert.That(delivered.StatusOf(), Is.EqualTo("Delivered"), "meme saisie par le chef de chantier, la livraison ne receptionne pas");
            Assert.That(delivered.HistoryTypes(), Does.Not.Contain("Received"));
            Assert.That(confirmed.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(received.StatusOf(), Is.EqualTo("Received"));
            Assert.That(LastEvents(received, 1), Is.EqualTo(new[] { "Received" }));
        });
    }

    [Test]
    public async Task A_purchase_order_is_read_whole_with_prices_and_phone_by_right()
    {
        var site = (await NewSiteAsync()).Id;
        var first = await ValidatedAsync(100m, siteId: site);
        var second = await ValidatedAsync(50m, siteId: site);
        var created = await Achats.PostAsync($"/api/v1/sites/{site}/purchase-orders", new
        {
            clientId = Guid.NewGuid(),
            supplierId = SupplierId,
            orderDate = Iso(Factory.Today()),
            lines = new object[] { new { requestId = first }, new { requestId = second } },
        });
        var orderId = (await created.JsonAsync()).Id();
        var url = $"/api/v1/sites/{site}/purchase-orders/{orderId}";

        var office = await (await Achats.GetAsync(url)).JsonAsync();
        var field = await (await Chef.GetAsync(url)).JsonAsync();
        var elsewhere = await Achats.GetAsync($"/api/v1/sites/{(await NewSiteAsync()).Id}/purchase-orders/{orderId}");
        var linked = (await ReadRequestAsync(first, siteId: site)).GetProperty("order").GetProperty("purchaseOrderId").GetGuid();
        await Achats.PostAsync($"{OrderUrl(site, second)}/cancel", new { reasonCode = "SupplierUnavailable" });
        var afterCancel = await (await Achats.GetAsync(url)).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(office.GetProperty("number").GetString(), Is.EqualTo("BC-001"));
            Assert.That(office.GetProperty("siteCode").GetString(), Is.Not.Empty);
            Assert.That(office.GetProperty("supplierName").GetString(), Is.Not.Empty);
            Assert.That(office.GetProperty("lines").EnumerateArray().Select(line => line.Id()), Is.EqualTo(new[] { first, second }));
            Assert.That(office.GetProperty("commercial").GetProperty("total").GetDecimal(), Is.EqualTo(117000m), "(100 + 50) sacs x 780");
            Assert.That(office.GetProperty("commercial").GetProperty("unpricedLineCount").GetInt32(), Is.Zero);
            Assert.That(field.TryGetProperty("commercial", out _), Is.False);
            Assert.That(field.GetRawText(), Does.Not.Contain("unitPrice"));
            Assert.That(field.TryGetProperty("supplierPhone", out _), Is.EqualTo(office.TryGetProperty("supplierPhone", out _)));
            Assert.That(elsewhere.StatusCode, Is.EqualTo(HttpStatusCode.NotFound));
            Assert.That(linked, Is.EqualTo(orderId));
            Assert.That(afterCancel.GetProperty("lines").EnumerateArray().Select(line => line.Id()), Is.EqualTo(new[] { first }));
        });
    }

    [Test]
    public async Task A_template_keeps_products_and_quantities_for_the_next_request()
    {
        var name = $"Coulage de dalle {Guid.NewGuid().ToString("N")[..6]}";
        object[] lines =
        [
            new { productId = CementId, quantity = new { value = 120m, unit = "sac" } },
            new { freeProductName = "Cales béton", quantity = new { value = 200m, unit = "u" } },
        ];

        var created = await Conducteur.PostAsync(Templates, new { name, lines });
        var duplicate = await Chef.PostAsync(Templates, new { name = $"  {name.ToUpperInvariant()} ", lines });
        var forbidden = await Achats.PostAsync(Templates, new { name = "Interdit", lines });
        var withoutUnit = await Chef.PostAsync(Templates, new { name = $"{name} bis", lines = new object[] { new { productId = CementId, quantity = new { value = 1m } } } });
        var empty = await Chef.PostAsync(Templates, new { name = $"{name} ter", lines = Array.Empty<object>() });
        var template = await created.JsonAsync();
        var listed = await (await Achats.GetAsync(Templates)).JsonAsync();
        var deleted = await Chef.DeleteAsync($"{Templates}/{template.Id()}");
        var deletedAgain = await Chef.DeleteAsync($"{Templates}/{template.Id()}");
        var after = await (await Chef.GetAsync(Templates)).JsonAsync();
        var reused = await Chef.PostAsync(Templates, new { name, lines });

        Assert.Multiple(async () =>
        {
            Assert.That(created.StatusCode, Is.EqualTo(HttpStatusCode.Created), await created.Content.ReadAsStringAsync());
            Assert.That(await CodeOf(duplicate), Is.EqualTo("MODELE_EXISTANT"));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(await CodeOf(withoutUnit), Is.EqualTo("UNITE_OBLIGATOIRE"));
            Assert.That(empty.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            var saved = listed.EnumerateArray().Single(item => item.Id() == template.Id()).GetProperty("lines");
            Assert.That(saved[0].GetProperty("product").GetProperty("productId").GetGuid(), Is.EqualTo(CementId));
            Assert.That(saved[0].GetProperty("quantity").GetProperty("unit").GetString(), Is.EqualTo("sac"));
            Assert.That(saved[0].GetProperty("productActive").GetBoolean(), Is.True);
            Assert.That(saved[1].GetProperty("product").GetProperty("freeName").GetString(), Is.EqualTo("Cales béton"));
            Assert.That(deleted.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(deletedAgain.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(after.EnumerateArray().Select(item => item.Id()), Does.Not.Contain(template.Id()));
            Assert.That(reused.StatusCode, Is.EqualTo(HttpStatusCode.Created), "un nom supprime se reprend");
        });
    }
}
