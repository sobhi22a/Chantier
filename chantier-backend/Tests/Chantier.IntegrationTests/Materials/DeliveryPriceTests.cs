using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Materials;

/// <summary>Prix unitaire facultatif d'une livraison (ADR 0017) : montant, droits et historique.</summary>
[TestFixture]
public class DeliveryPriceTests
{
    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _admin = null!;
    private ApiSession _chef = null!;

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _factory = new ChantierWebApplicationFactory();
        _admin = await _factory.SignInAsync(RoleNames.Admin);
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private static object Delivery(decimal? unitPrice, decimal quantity = 10m) => new
    {
        clientId = Guid.NewGuid(),
        freeSupplierName = "Fournisseur Fictif",
        freeProductName = "Gravier fictif",
        quantity = new { value = quantity, unit = "m3" },
        deliveryDate = "2026-10-05",
        unitPrice,
    };

    private static IEnumerable<string?> HistoryTypes(JsonElement delivery)
        => delivery.GetProperty("history").EnumerateArray().Select(item => item.GetProperty("type").GetString());

    [Test]
    public async Task A_delivery_price_gives_the_amount_follows_the_quantity_and_stays_hidden_without_the_right()
    {
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id]);
        var deliveries = $"{SiteBase}/{site.Id}/deliveries";

        var forbidden = await _chef.PostAsync(deliveries, Delivery(100m));
        var invalid = await _admin.PostAsync(deliveries, Delivery(0m));
        var response = await _admin.PostAsync(deliveries, Delivery(1500.5m));
        var created = await response.JsonAsync();
        var url = $"{deliveries}/{created.GetProperty("id").GetGuid()}";
        var updated = await (await _admin.PutAsync(url, new
        {
            version = created.GetProperty("version").GetString(),
            quantity = new { value = 4m, unit = "m3" },
            unitPrice = 2000m,
        })).JsonAsync();
        var seenByChef = await (await _chef.GetAsync(url)).JsonAsync();
        var without = await (await _chef.PostAsync(deliveries, Delivery(null))).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(invalid.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), created.ToString());
            // 10 m3 x 1 500,50 DA.
            Assert.That(created.GetProperty("commercial").GetProperty("amount").GetDecimal(), Is.EqualTo(15005m));
            Assert.That(created.GetProperty("commercial").GetProperty("unitPrice").GetDecimal(), Is.EqualTo(1500.5m));
            Assert.That(updated.GetProperty("commercial").GetProperty("amount").GetDecimal(), Is.EqualTo(8000m), updated.ToString());
            Assert.That(HistoryTypes(updated), Does.Contain("DeliveryPriceEdited").And.Contain("DeliveryEdited"));
            Assert.That(seenByChef.TryGetProperty("commercial", out _), Is.False);
            Assert.That(HistoryTypes(seenByChef), Does.Not.Contain("DeliveryPriceEdited"));
            Assert.That(without.TryGetProperty("commercial", out _), Is.False);
        });
    }
}
