using System.IO.Compression;
using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Payroll;

/// <summary>Utilisateurs dans la paie, prix par defaut des unites et export Excel.</summary>
[TestFixture]
public class PayrollUsersAndRatesTests
{
    private const string Payroll = "/api/v1/payroll";
    private const string UnitRates = "/api/v1/payroll/unit-rates";

    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _admin = null!;
    private ApiSession _chef = null!;
    private Guid _mason;

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _factory = new ChantierWebApplicationFactory();
        _admin = await _factory.SignInAsync(RoleNames.Admin);
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
        var trades = await (await _chef.GetAsync("/api/v1/trades")).JsonAsync();
        _mason = trades.GetProperty("items").EnumerateArray()
            .Single(trade => trade.GetProperty("nameFr").GetString() == "Maçon").GetProperty("id").GetGuid();
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private static async Task<string?> CodeAsync(HttpResponseMessage response) => (await response.JsonAsync()).GetProperty("code").GetString();

    private async Task<JsonElement> MonthAsync(string query)
        => await (await _admin.GetAsync($"{Payroll}?{query}")).JsonAsync();

    private static List<JsonElement> Rows(JsonElement month) => month.GetProperty("rows").EnumerateArray().ToList();

    [Test]
    public async Task A_user_is_paid_monthly_listed_with_the_users_and_never_among_the_workers()
    {
        var id = _chef.Account.Id;
        var before = Rows(await MonthAsync("month=2024-02")).Single(row => row.GetProperty("tierId").GetGuid() == id);
        var perTask = await _admin.PutAsync($"{Payroll}/workers/{id}", new { mode = "PerTask", taskPayFrom = "2024-02-01" });
        var settings = await _admin.PutAsync($"{Payroll}/workers/{id}", new { mode = "Monthly", monthlySalary = 60000m });
        var slip = await _admin.PostAsync($"{Payroll}/payslips", new { tierId = id, month = "2024-02" });

        var users = await MonthAsync("month=2024-02&kind=User");
        var workers = await MonthAsync("month=2024-02&kind=Worker");
        var tiers = await (await _admin.GetAsync("/api/v1/tiers?pageSize=100")).JsonAsync();
        var direct = await _admin.GetAsync($"/api/v1/tiers/{id}");
        var export = await _admin.GetAsync($"{Payroll}/export?month=2024-02&kind=User");
        using var archive = new ZipArchive(new MemoryStream(await export.Content.ReadAsByteArrayAsync()));
        using var reader = new StreamReader(archive.GetEntry("xl/worksheets/sheet1.xml")!.Open());
        var sheet = await reader.ReadToEndAsync();
        var forbidden = await _chef.GetAsync($"{Payroll}/export?month=2024-02");

        Assert.Multiple(async () =>
        {
            Assert.That(before.GetProperty("kind").GetString(), Is.EqualTo("User"));
            Assert.That(perTask.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(settings.StatusCode, Is.EqualTo(HttpStatusCode.OK), await settings.Content.ReadAsStringAsync());
            Assert.That(slip.StatusCode, Is.EqualTo(HttpStatusCode.OK), await slip.Content.ReadAsStringAsync());
            Assert.That(Rows(users).Select(row => row.GetProperty("kind").GetString()), Is.All.EqualTo("User"));
            Assert.That(users.GetProperty("total").GetDecimal(), Is.EqualTo(60000m));
            Assert.That(users.GetProperty("unpaidCount").GetInt32(), Is.EqualTo(1));
            Assert.That(Rows(workers).Select(row => row.GetProperty("tierId").GetGuid()), Does.Not.Contain(id));
            Assert.That(workers.GetProperty("total").GetDecimal(), Is.Zero);
            Assert.That(
                tiers.GetProperty("items").EnumerateArray().Select(tier => tier.GetProperty("id").GetGuid()), Does.Not.Contain(id));
            Assert.That(direct.StatusCode, Is.EqualTo(HttpStatusCode.NotFound));
            Assert.That(export.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(export.Content.Headers.ContentDisposition!.FileName, Is.EqualTo("paie-2024-02.xlsx"));
            Assert.That(sheet, Does.Contain(_chef.Account.FullName).And.Contain("<v>60000</v>").And.Contain("Total"));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }

    [Test]
    public async Task The_default_unit_price_pays_a_task_without_a_personal_rate()
    {
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id]);
        var tier = await (await _chef.PostAsync("/api/v1/tiers", new { fullName = "Plaquiste Fictif", tradeIds = new[] { _mason } })).JsonAsync();
        var worker = tier.GetProperty("id").GetGuid();
        var zone = await (await _chef.PostAsync(
            $"{SiteBase}/{site.Id}/zones", new { block = "RDC", roomType = "Classroom", roomNumber = 1 })).JsonAsync();
        var task = await _chef.PostAsync($"{SiteBase}/{site.Id}/tasks", new
        {
            tierId = worker,
            tradeId = _mason,
            unit = "ml",
            completedOn = "2026-10-05",
            plannedDate = "2026-10-01",
            lines = new[] { new { clientId = Guid.NewGuid(), zoneId = zone.GetProperty("id").GetGuid(), quantity = 10m } },
        });

        var created = await _admin.PostAsync(UnitRates, new { unit = "ml", unitPrice = 150.5m });
        var rate = await created.JsonAsync();
        var duplicate = await _admin.PostAsync(UnitRates, new { unit = "ml", unitPrice = 1m });
        var invalid = await _admin.PostAsync(UnitRates, new { unit = "m3", unitPrice = 0m });
        var forbidden = await _chef.PostAsync(UnitRates, new { unit = "m3", unitPrice = 10m });
        var settings = await (await _admin.PutAsync(
            $"{Payroll}/workers/{worker}", new { mode = "PerTask", taskPayFrom = "2026-10-01" })).JsonAsync();
        var slip = await (await _admin.PostAsync($"{Payroll}/payslips", new { tierId = worker, month = "2026-10" })).JsonAsync();

        var url = $"{UnitRates}/{rate.GetProperty("id").GetGuid()}";
        var updated = await _admin.PutAsync(url, new { version = rate.GetProperty("version").GetString(), unitPrice = 200m });
        var stale = await _admin.PutAsync(url, new { version = rate.GetProperty("version").GetString(), unitPrice = 300m });
        var deleted = await _admin.DeleteAsync(url);
        var again = await _admin.PostAsync(UnitRates, new { unit = "ml", unitPrice = 175m });

        Assert.Multiple(async () =>
        {
            Assert.That(task.StatusCode, Is.EqualTo(HttpStatusCode.OK), await task.Content.ReadAsStringAsync());
            Assert.That(created.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(await CodeAsync(duplicate), Is.EqualTo("PRIX_UNITE_EXISTANT"));
            Assert.That(invalid.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(settings.GetProperty("missingRates").GetArrayLength(), Is.Zero);
            // 10 ml x 150,50 DA.
            Assert.That(slip.GetProperty("netAmount").GetDecimal(), Is.EqualTo(1505m), slip.ToString());
            Assert.That(updated.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(stale.StatusCode, Is.EqualTo(HttpStatusCode.Conflict));
            Assert.That(deleted.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(again.StatusCode, Is.EqualTo(HttpStatusCode.Created));
        });
    }
}
