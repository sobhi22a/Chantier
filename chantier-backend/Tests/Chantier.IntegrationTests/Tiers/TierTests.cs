using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Tiers;

/// <summary>Tiers (ouvriers, macons...) : metiers multiples, telephone reserve, affectation aux chantiers.</summary>
[TestFixture]
public class TierTests
{
    private const string TiersUrl = "/api/v1/tiers";
    private const string TradesUrl = "/api/v1/trades";

    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _admin = null!;
    private ApiSession _chef = null!;
    private List<Guid> _trades = [];

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _factory = new ChantierWebApplicationFactory();
        _admin = await _factory.SignInAsync(RoleNames.Admin);
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
        var list = await (await _admin.GetAsync(TradesUrl)).JsonAsync();
        _trades = list.GetProperty("items").EnumerateArray().Select(trade => trade.GetProperty("id").GetGuid()).ToList();
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private static object Body(IEnumerable<Guid> tradeIds, Guid? clientId = null, string? version = null)
        => new { clientId, version, fullName = "Ouvrier Fictif", phone = "0550 00 00 41", tradeIds = tradeIds.ToArray() };

    private static async Task<string?> CodeAsync(HttpResponseMessage response) => (await response.JsonAsync()).GetProperty("code").GetString();

    private static List<Guid> TradeIds(JsonElement tier)
        => tier.GetProperty("trades").EnumerateArray().Select(trade => trade.GetProperty("tradeId").GetGuid()).ToList();

    private async Task<JsonElement> CreateTierAsync(params Guid[] tradeIds)
    {
        var response = await _chef.PostAsync(TiersUrl, Body(tradeIds));
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
        return await response.JsonAsync();
    }

    [Test]
    public void Default_trades_are_seeded() => Assert.That(_trades, Has.Count.GreaterThanOrEqualTo(10));

    [Test]
    public async Task A_person_has_several_trades_that_can_be_replaced_and_the_version_moves()
    {
        var created = await CreateTierAsync(_trades[0], _trades[1]);
        var url = $"{TiersUrl}/{created.GetProperty("id").GetGuid()}";

        var response = await _chef.PutAsync(url, Body([_trades[1], _trades[2], _trades[3]], version: created.GetProperty("version").GetString()));
        var updated = await response.JsonAsync();
        var stale = await _chef.PutAsync(url, Body([_trades[0]], version: created.GetProperty("version").GetString()));
        var filtered = await (await _chef.GetAsync($"{TiersUrl}?tradeId={_trades[3]}&pageSize=200")).JsonAsync();

        Assert.Multiple(async () =>
        {
            Assert.That(TradeIds(created), Is.EquivalentTo(new[] { _trades[0], _trades[1] }));
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(TradeIds(updated), Is.EquivalentTo(new[] { _trades[1], _trades[2], _trades[3] }));
            Assert.That(updated.GetProperty("version").GetString(), Is.Not.EqualTo(created.GetProperty("version").GetString()));
            Assert.That(await CodeAsync(stale), Is.EqualTo("CONFLIT_VERSION"));
            Assert.That(filtered.GetProperty("items").EnumerateArray().Select(item => item.GetProperty("id").GetGuid()), Does.Contain(created.GetProperty("id").GetGuid()));
        });
    }

    [Test]
    public async Task A_person_needs_a_trade_and_the_same_client_id_creates_one_person()
    {
        var none = await _chef.PostAsync(TiersUrl, Body([]));
        var clientId = Guid.NewGuid();
        var first = await (await _chef.PostAsync(TiersUrl, Body([_trades[0]], clientId))).JsonAsync();
        var second = await (await _chef.PostAsync(TiersUrl, Body([_trades[0]], clientId))).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(none.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(second.GetProperty("id").GetGuid(), Is.EqualTo(first.GetProperty("id").GetGuid()));
        });
    }

    [Test]
    public async Task A_deactivated_trade_cannot_be_given_to_a_new_person()
    {
        var trade = await (await _admin.PostAsync(TradesUrl, new { nameFr = "Métier " + Guid.NewGuid().ToString("N")[..8] })).JsonAsync();
        var id = trade.GetProperty("id").GetGuid();
        var duplicate = await _admin.PostAsync(TradesUrl, new { nameFr = trade.GetProperty("nameFr").GetString()!.ToUpperInvariant() });
        await _admin.PostAsync($"{TradesUrl}/{id}/deactivate");

        var response = await _chef.PostAsync(TiersUrl, Body([id]));

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(duplicate), Is.EqualTo("METIER_EXISTANT"));
            Assert.That(await CodeAsync(response), Is.EqualTo("METIER_INACTIF"));
        });
    }

    [Test]
    public async Task Assignment_is_idempotent_isolated_by_site_and_hides_the_phone_without_permission()
    {
        var crewLeader = await _factory.SignInAsync(RoleNames.ChefEquipe);
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id, crewLeader.Account.Id]);
        var other = await _factory.SeedSiteAsync();
        var tierId = (await CreateTierAsync(_trades[0], _trades[1])).GetProperty("id").GetGuid();
        var url = $"{SiteBase}/{site.Id}/tiers/{tierId}";

        var first = await _chef.PutAsync(url);
        var again = await _chef.PutAsync(url);
        var foreign = await _chef.PutAsync($"{SiteBase}/{other.Id}/tiers/{tierId}");
        var seenByChef = await (await _chef.GetAsync($"{SiteBase}/{site.Id}/tiers")).JsonAsync();
        var seenByCrew = await (await crewLeader.GetAsync($"{SiteBase}/{site.Id}/tiers")).Content.ReadAsStringAsync();
        var crewList = await crewLeader.GetAsync(TiersUrl);
        var removed = await _chef.DeleteAsync(url);
        var empty = await (await _chef.GetAsync($"{SiteBase}/{site.Id}/tiers")).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(first.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(again.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(foreign.StatusCode, Is.EqualTo(HttpStatusCode.NotFound));
            Assert.That(seenByChef.GetProperty("items")[0].GetProperty("phone").GetString(), Is.EqualTo("0550 00 00 41"));
            Assert.That(seenByCrew, Does.Contain("Ouvrier Fictif").And.Not.Contain("0550"));
            Assert.That(crewList.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(removed.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(empty.GetProperty("items").GetArrayLength(), Is.Zero);
        });
    }

    [Test]
    public async Task A_deactivated_person_or_an_archived_site_refuses_assignment()
    {
        var site = await _factory.SeedSiteAsync();
        var archived = await _factory.SeedSiteAsync(archived: true);
        var tierId = (await CreateTierAsync(_trades[0])).GetProperty("id").GetGuid();

        var onArchived = await _admin.PutAsync($"{SiteBase}/{archived.Id}/tiers/{tierId}");
        await _admin.PostAsync($"{TiersUrl}/{tierId}/deactivate");
        var inactive = await _admin.PutAsync($"{SiteBase}/{site.Id}/tiers/{tierId}");

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(onArchived), Is.EqualTo("CHANTIER_ARCHIVE"));
            Assert.That(await CodeAsync(inactive), Is.EqualTo("TIERS_INACTIF"));
        });
    }
}
