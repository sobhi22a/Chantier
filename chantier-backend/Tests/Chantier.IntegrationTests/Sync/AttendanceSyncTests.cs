using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Sync;

/// <summary>Pointage hors ligne (ADR 0027) : idempotent, premiere saisie retenue, limite aux chantiers, repris au pull.</summary>
[TestFixture]
public class AttendanceSyncTests
{
    private const string Push = "/api/v1/sync/push";
    private const string Changes = "/api/v1/sync/changes";

    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _chef = null!;
    private Guid _site;
    private Guid _worker;
    private Guid _elsewhere;

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _factory = new ChantierWebApplicationFactory();
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
        var admin = await _factory.SignInAsync(RoleNames.Admin);
        var trades = await (await _chef.GetAsync("/api/v1/trades")).JsonAsync();
        var trade = trades.GetProperty("items")[0].GetProperty("id").GetGuid();
        _site = (await _factory.SeedSiteAsync(members: [_chef.Account.Id])).Id;
        _worker = await TierAsync(_chef, "Ouvrier Hors Ligne", trade);
        await _chef.PutAsync($"{SiteBase}/{_site}/tiers/{_worker}", new { });
        _elsewhere = await TierAsync(admin, "Ouvrier Autre Chantier", trade);
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private static async Task<Guid> TierAsync(ApiSession session, string name, Guid trade)
        => (await (await session.PostAsync("/api/v1/tiers", new { fullName = name, tradeIds = new[] { trade } })).JsonAsync())
            .GetProperty("id").GetGuid();

    private object Operation(Guid clientId, Guid tierId, string date, string? type, string? baseType = null) => new
    {
        clientId,
        entity = "attendance",
        operation = "update",
        siteId = _site,
        payload = new Dictionary<string, object?>
        {
            ["tierId"] = tierId,
            ["date"] = date,
            ["type"] = type,
            ["note"] = null,
            ["base"] = new Dictionary<string, object?> { ["type"] = baseType, ["note"] = null },
        },
    };

    private async Task<JsonElement> PushAsync(ApiSession session, object operation)
        => (await (await session.PostAsync(Push, new { operations = new[] { operation } })).JsonAsync()).GetProperty("results")[0];

    private static string? Status(JsonElement result) => result.GetProperty("status").GetString();

    private async Task<List<JsonElement>> PullAsync(string? since = null)
    {
        var rows = new List<JsonElement>();
        while (true)
        {
            var page = await (await _chef.GetAsync($"{Changes}?limit=500{(since is null ? string.Empty : $"&since={since}")}")).JsonAsync();
            rows.AddRange(page.GetProperty("changes").EnumerateArray());
            since = page.GetProperty("cursor").GetString();
            if (!page.GetProperty("hasMore").GetBoolean())
            {
                return rows;
            }
        }
    }

    private static string Today => DateTime.UtcNow.ToString("yyyy-MM-dd");

    [Test]
    public async Task A_mark_is_applied_once_received_by_pull_and_the_first_one_wins()
    {
        var date = Today;
        var clientId = Guid.NewGuid();
        var applied = await PushAsync(_chef, Operation(clientId, _worker, date, "Absent"));
        var again = await PushAsync(_chef, Operation(clientId, _worker, date, "Absent"));
        // Un second telephone croyait encore la personne presente.
        var late = await PushAsync(_chef, Operation(Guid.NewGuid(), _worker, date, "Late"));
        var pulled = await PullAsync();
        var removed = await PushAsync(_chef, Operation(Guid.NewGuid(), _worker, date, null, "Absent"));

        Assert.Multiple(() =>
        {
            Assert.That(Status(applied), Is.EqualTo("applied"));
            Assert.That(Status(again), Is.EqualTo("duplicate"));
            Assert.That(Status(late), Is.EqualTo("conflict"));
            Assert.That(late.GetProperty("current").GetProperty("type").GetString(), Is.EqualTo("Absent"));
            Assert.That(
                pulled.Where(row => row.GetProperty("entity").GetString() == "attendance")
                    .Select(row => row.GetProperty("data").GetProperty("tierId").GetGuid()),
                Does.Contain(_worker));
            Assert.That(
                pulled.Where(row => row.GetProperty("entity").GetString() == "sitePerson")
                    .Select(row => row.GetProperty("data").GetProperty("tierId").GetGuid()),
                Does.Contain(_worker));
            Assert.That(Status(removed), Is.EqualTo("applied"));
            Assert.That(removed.GetProperty("resource").GetProperty("type").ValueKind, Is.EqualTo(JsonValueKind.Null));
        });
    }

    [Test]
    public async Task Other_sites_future_dates_and_roles_without_the_right_are_rejected()
    {
        var hidden = await PushAsync(_chef, Operation(Guid.NewGuid(), _elsewhere, Today, "Absent"));
        var future = await PushAsync(_chef, Operation(Guid.NewGuid(), _worker, "2099-01-01", "Absent"));
        var incomplete = await PushAsync(_chef, Operation(Guid.NewGuid(), _worker, "2026-10", "Absent"));
        var team = await _factory.SignInAsync(RoleNames.ChefEquipe);
        var forbidden = await PushAsync(team, Operation(Guid.NewGuid(), _worker, Today, "Absent"));

        Assert.Multiple(() =>
        {
            Assert.That(hidden.GetProperty("code").GetString(), Is.EqualTo("INTROUVABLE"));
            Assert.That(future.GetProperty("code").GetString(), Is.EqualTo("DATE_INVALIDE"));
            Assert.That(incomplete.GetProperty("code").GetString(), Is.EqualTo("DATE_INVALIDE"));
            Assert.That(forbidden.GetProperty("code").GetString(), Is.EqualTo("INTERDIT"));
        });
    }
}
