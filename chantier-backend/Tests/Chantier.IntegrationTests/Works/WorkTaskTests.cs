using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Works;

/// <summary>Taches par zone (superficie, ouvrier, metier) et travail realise par personne.</summary>
[TestFixture]
public class WorkTaskTests
{
    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _chef = null!;
    private ApiSession _conducteur = null!;
    private Guid _mason;
    private Guid _painter;

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _factory = new ChantierWebApplicationFactory();
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
        _conducteur = await _factory.SignInAsync(RoleNames.ConducteurTravaux);
        var trades = await (await _chef.GetAsync("/api/v1/trades")).JsonAsync();
        var byName = trades.GetProperty("items").EnumerateArray()
            .ToDictionary(trade => trade.GetProperty("nameFr").GetString()!, trade => trade.GetProperty("id").GetGuid());
        _mason = byName["Maçon"];
        _painter = byName["Peintre"];
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private sealed record Setup(string Url, Guid SiteId, Guid Worker, List<Guid> Zones);

    private static async Task<string?> CodeAsync(HttpResponseMessage response) => (await response.JsonAsync()).GetProperty("code").GetString();

    /// <summary>Chantier avec un ouvrier (macon et peintre) affecte et des classes.</summary>
    private async Task<Setup> ArrangeAsync(int classrooms = 3)
    {
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id, _conducteur.Account.Id]);
        var worker = await CreateWorkerAsync(site.Id);
        var zones = new List<Guid>();
        for (var number = 1; number <= classrooms; number++)
        {
            var response = await _chef.PostAsync(
                $"{SiteBase}/{site.Id}/zones",
                new { block = "RDC", roomType = "Classroom", roomNumber = number, area = 48.5m });
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
            zones.Add((await response.JsonAsync()).GetProperty("id").GetGuid());
        }

        return new Setup($"{SiteBase}/{site.Id}/tasks", site.Id, worker, zones);
    }

    private async Task<Guid> CreateWorkerAsync(Guid siteId, bool assign = true)
    {
        var tier = await (await _chef.PostAsync(
            "/api/v1/tiers",
            new { fullName = "Ouvrier Fictif", wilaya = "Blida", commune = "Boufarik", address = "Cité fictive", tradeIds = new[] { _mason, _painter } })).JsonAsync();
        Assert.That(tier.GetProperty("commune").GetString(), Is.EqualTo("Boufarik"));
        var id = tier.GetProperty("id").GetGuid();
        if (assign)
        {
            await _chef.PutAsync($"{SiteBase}/{siteId}/tiers/{id}");
        }

        return id;
    }

    private static object Body(Guid worker, Guid trade, string? completedOn, params (Guid Zone, decimal Quantity, Guid ClientId)[] lines)
        => new
        {
            tierId = worker,
            tradeId = trade,
            unit = "m2",
            plannedDate = "2026-10-01",
            completedOn,
            lines = lines.Select(line => new { clientId = line.ClientId, zoneId = line.Zone, quantity = line.Quantity }).ToArray(),
        };

    private static List<JsonElement> Items(JsonElement json) => json.GetProperty("items").EnumerateArray().ToList();

    [Test]
    public async Task One_worker_gets_one_numbered_task_per_zone_and_a_resend_creates_nothing()
    {
        var setup = await ArrangeAsync();
        var body = Body(setup.Worker, _mason, null, [.. setup.Zones.Select(zone => (zone, 48.5m, Guid.NewGuid()))]);

        var first = Items(await (await _chef.PostAsync(setup.Url, body)).JsonAsync());
        var second = Items(await (await _chef.PostAsync(setup.Url, body)).JsonAsync());
        var list = await (await _chef.GetAsync(setup.Url)).JsonAsync();
        var zoneWorkers = Items(await (await _chef.GetAsync($"{SiteBase}/{setup.SiteId}/zone-workers")).JsonAsync());

        Assert.Multiple(() =>
        {
            Assert.That(first.Select(task => task.GetProperty("number").GetString()), Is.EqualTo(new[] { "T-001", "T-002", "T-003" }));
            Assert.That(second.Select(task => task.GetProperty("id").GetGuid()), Is.EqualTo(first.Select(task => task.GetProperty("id").GetGuid())));
            Assert.That(list.GetProperty("totalCount").GetInt32(), Is.EqualTo(3));
            Assert.That(first[0].GetProperty("zone").GetProperty("area").GetDecimal(), Is.EqualTo(48.5m));
            Assert.That(first[0].GetProperty("status").GetString(), Is.EqualTo("Planned"));
            Assert.That(zoneWorkers.Select(row => row.GetProperty("zoneId").GetGuid()), Is.EquivalentTo(setup.Zones));
        });
    }

    [Test]
    public async Task The_report_counts_only_finished_work_by_month_trade_and_unit()
    {
        var setup = await ArrangeAsync();
        await _chef.PostAsync(setup.Url, Body(setup.Worker, _mason, "2026-10-15", (setup.Zones[0], 48.5m, Guid.NewGuid()), (setup.Zones[1], 30.25m, Guid.NewGuid())));
        await _chef.PostAsync(setup.Url, Body(setup.Worker, _painter, "2026-11-02", (setup.Zones[0], 120m, Guid.NewGuid())));
        await _chef.PostAsync(setup.Url, Body(setup.Worker, _mason, null, (setup.Zones[2], 999m, Guid.NewGuid())));
        var reportUrl = $"{SiteBase}/{setup.SiteId}/work-report";

        var october = await (await _chef.GetAsync($"{reportUrl}?month=2026-10")).JsonAsync();
        var all = await (await _chef.GetAsync(reportUrl)).JsonAsync();
        var badMonth = await _chef.GetAsync($"{reportUrl}?month=10-2026");

        var worker = october.GetProperty("workers")[0];
        Assert.Multiple(async () =>
        {
            Assert.That(october.GetProperty("workers").GetArrayLength(), Is.EqualTo(1));
            Assert.That(worker.GetProperty("zoneCount").GetInt32(), Is.EqualTo(2));
            Assert.That(worker.GetProperty("totals")[0].GetProperty("value").GetDecimal(), Is.EqualTo(78.75m));
            Assert.That(all.GetProperty("totals")[0].GetProperty("value").GetDecimal(), Is.EqualTo(198.75m));
            Assert.That(all.GetProperty("workers")[0].GetProperty("lines").GetArrayLength(), Is.EqualTo(2));
            Assert.That(await CodeAsync(badMonth), Is.EqualTo("DATE_INVALIDE"));
        });
    }

    [Test]
    public async Task A_task_follows_its_statuses_and_only_the_works_manager_accepts_it()
    {
        var setup = await ArrangeAsync(1);
        var task = Items(await (await _chef.PostAsync(setup.Url, Body(setup.Worker, _mason, null, (setup.Zones[0], 10m, Guid.NewGuid())))).JsonAsync())[0];
        var url = $"{setup.Url}/{task.GetProperty("id").GetGuid()}";

        var early = await _conducteur.PostAsync($"{url}/accept");
        var done = await _chef.PostAsync($"{url}/complete", new { completedOn = "2026-10-20" });
        var forbidden = await _chef.PostAsync($"{url}/accept");
        var accepted = await (await _conducteur.PostAsync($"{url}/accept")).JsonAsync();
        var locked = await _chef.PutAsync(url, new
        {
            version = accepted.GetProperty("version").GetString(),
            zoneId = setup.Zones[0],
            tierId = setup.Worker,
            tradeId = _mason,
            quantity = 11m,
            unit = "m2",
            plannedDate = "2026-10-01",
        });
        var chefCancel = await _chef.PostAsync($"{url}/cancel", new { reason = "Erreur de saisie" });
        var cancelled = await (await _conducteur.PostAsync($"{url}/cancel", new { reason = "Erreur de saisie" })).JsonAsync();
        var report = await (await _chef.GetAsync($"{SiteBase}/{setup.SiteId}/work-report")).JsonAsync();

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(early), Is.EqualTo("TRANSITION_INTERDITE"));
            Assert.That(done.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(accepted.GetProperty("history").EnumerateArray().Select(change => change.GetProperty("toStatus").GetString()),
                Is.EqualTo(new[] { "Planned", "InProgress", "Done", "Accepted" }));
            Assert.That(await CodeAsync(locked), Is.EqualTo("TACHE_VERROUILLEE"));
            Assert.That(chefCancel.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(cancelled.GetProperty("status").GetString(), Is.EqualTo("Cancelled"));
            Assert.That(report.GetProperty("workers").GetArrayLength(), Is.Zero);
        });
    }

    [Test]
    public async Task Assigning_work_adds_the_worker_to_the_site_and_one_worker_works_on_several_sites_at_once()
    {
        var first = await ArrangeAsync(1);
        var second = await ArrangeAsync(1);
        var worker = await CreateWorkerAsync(first.SiteId, assign: false);

        async Task<bool> IsOnSiteAsync(Guid siteId)
            => Items(await (await _chef.GetAsync($"{SiteBase}/{siteId}/tiers")).JsonAsync())
                .Any(row => row.GetProperty("tierId").GetGuid() == worker);

        var refused = await _chef.PostAsync(first.Url, Body(worker, _mason, null, (second.Zones[0], 10m, Guid.NewGuid())));
        var afterRefusal = await IsOnSiteAsync(first.SiteId);
        var onFirst = await _chef.PostAsync(first.Url, Body(worker, _mason, "2026-10-10", (first.Zones[0], 10m, Guid.NewGuid())));
        var onSecond = await _chef.PostAsync(second.Url, Body(worker, _painter, "2026-10-10", (second.Zones[0], 20m, Guid.NewGuid())));
        var stillOnFirst = await IsOnSiteAsync(first.SiteId);
        var onBoth = await IsOnSiteAsync(second.SiteId);

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(refused), Is.EqualTo("ZONE_HORS_CHANTIER"));
            Assert.That(afterRefusal, Is.False);
            Assert.That(onFirst.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(onSecond.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(stillOnFirst, Is.True);
            Assert.That(onBoth, Is.True);
        });
    }

    [Test]
    public async Task Invalid_workers_zones_quantities_and_dates_are_refused()
    {
        var setup = await ArrangeAsync(1);
        var other = await ArrangeAsync(1);
        var line = (setup.Zones[0], 10m, Guid.NewGuid());

        var foreignZone = await _chef.PostAsync(setup.Url, Body(setup.Worker, _mason, null, (other.Zones[0], 10m, Guid.NewGuid())));
        var zero = await _chef.PostAsync(setup.Url, Body(setup.Worker, _mason, null, (setup.Zones[0], 0m, Guid.NewGuid())));
        var future = await _chef.PostAsync(setup.Url, Body(setup.Worker, _mason, "2099-01-01", line));
        var otherSite = await _chef.GetAsync($"{SiteBase}/{(await _factory.SeedSiteAsync()).Id}/tasks");

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(foreignZone), Is.EqualTo("ZONE_HORS_CHANTIER"));
            Assert.That(await CodeAsync(zero), Is.EqualTo("QUANTITE_INVALIDE"));
            Assert.That(await CodeAsync(future), Is.EqualTo("DATE_INVALIDE"));
            Assert.That(otherSite.StatusCode, Is.EqualTo(HttpStatusCode.NotFound));
        });
    }
}
