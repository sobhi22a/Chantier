using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Payroll;

/// <summary>Pointage mensuel : un écart par personne et par jour, limité aux chantiers, repris par la paie.</summary>
[TestFixture]
public class AttendanceTests
{
    private const string Attendance = "/api/v1/attendance";

    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _admin = null!;
    private ApiSession _chef = null!;
    private Guid _worker;
    private Guid _elsewhere;

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _factory = new ChantierWebApplicationFactory();
        _admin = await _factory.SignInAsync(RoleNames.Admin);
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
        var trades = await (await _chef.GetAsync("/api/v1/trades")).JsonAsync();
        var trade = trades.GetProperty("items")[0].GetProperty("id").GetGuid();
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id]);
        _worker = await TierAsync(_chef, "Ouvrier Pointé", trade);
        var link = await _chef.PutAsync($"{SiteBase}/{site.Id}/tiers/{_worker}", new { });
        Assert.That(link.IsSuccessStatusCode, Is.True, await link.Content.ReadAsStringAsync());
        _elsewhere = await TierAsync(_admin, "Ouvrier Ailleurs", trade);
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private static async Task<Guid> TierAsync(ApiSession session, string name, Guid trade)
        => (await (await session.PostAsync("/api/v1/tiers", new { fullName = name, tradeIds = new[] { trade } })).JsonAsync())
            .GetProperty("id").GetGuid();

    private static async Task<List<JsonElement>> RowsAsync(ApiSession session, string month)
        => (await (await session.GetAsync($"{Attendance}?month={month}")).JsonAsync()).GetProperty("rows").EnumerateArray().ToList();

    private static JsonElement Row(IEnumerable<JsonElement> rows, Guid person) => rows.Single(row => row.GetProperty("tierId").GetGuid() == person);

    [Test]
    public async Task One_mark_per_person_and_day_counted_in_the_month_and_removable()
    {
        var url = $"{Attendance}/{_worker}";
        var first = await _chef.PutAsync($"{url}/2026-09-01", new { type = "Absent" });
        await _chef.PutAsync($"{url}/2026-09-01", new { type = "Absent", note = " Pas venu " });
        await _chef.PutAsync($"{url}/2026-09-02", new { type = "HalfDay" });
        await _chef.PutAsync($"{url}/2026-09-03", new { type = "Late" });
        await _chef.PutAsync($"{url}/2026-09-04", new { type = "Absent" });
        var removed = await _chef.DeleteAsync($"{url}/2026-09-04");
        var removedAgain = await _chef.DeleteAsync($"{url}/2026-09-04");
        var row = Row(await RowsAsync(_chef, "2026-09"), _worker);
        var future = await _chef.PutAsync($"{url}/2099-01-01", new { type = "Absent" });
        var incomplete = await _chef.PutAsync($"{url}/2026-09", new { type = "Absent" });

        Assert.Multiple(() =>
        {
            Assert.That(first.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(removed.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(removedAgain.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(row.GetProperty("absenceDays").GetDecimal(), Is.EqualTo(1.5m));
            Assert.That(row.GetProperty("lateCount").GetInt32(), Is.EqualTo(1));
            Assert.That(row.GetProperty("marks").GetArrayLength(), Is.EqualTo(3));
            Assert.That(row.GetProperty("marks")[0].GetProperty("note").GetString(), Is.EqualTo("Pas venu"));
            Assert.That(row.GetProperty("marks")[0].GetProperty("recordedByName").GetString(), Is.EqualTo(_chef.Account.FullName));
            Assert.That(future.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(incomplete.IsSuccessStatusCode, Is.False);
        });
    }

    [Test]
    public async Task A_site_manager_only_sees_and_marks_the_people_of_his_sites()
    {
        var rows = await RowsAsync(_chef, "2026-08");
        var hidden = await _chef.PutAsync($"{Attendance}/{_elsewhere}/2026-08-01", new { type = "Absent" });
        var all = await RowsAsync(_admin, "2026-08");
        var team = await _factory.SignInAsync(RoleNames.ChefEquipe);
        var forbidden = await team.GetAsync($"{Attendance}?month=2026-08");

        Assert.Multiple(() =>
        {
            Assert.That(rows.Select(row => row.GetProperty("tierId").GetGuid()), Does.Contain(_worker).And.Not.Contain(_elsewhere));
            Assert.That(hidden.StatusCode, Is.EqualTo(HttpStatusCode.NotFound));
            Assert.That(all.Select(row => row.GetProperty("tierId").GetGuid()), Does.Contain(_elsewhere));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }

    [Test]
    public async Task Payroll_takes_the_recorded_absence_days_including_for_a_user_account()
    {
        // Un compte sans fiche de tiers : le pointage la crée.
        var marked = await _admin.PutAsync($"{Attendance}/{_chef.Account.Id}/2026-07-05", new { type = "Absent" });
        await _admin.PutAsync($"/api/v1/payroll/workers/{_chef.Account.Id}", new { mode = "Monthly", monthlySalary = 52000m });
        await _admin.PostAsync("/api/v1/payroll/generate", new { month = "2026-07" });
        var month = await (await _admin.GetAsync("/api/v1/payroll?month=2026-07")).JsonAsync();
        var row = month.GetProperty("rows").EnumerateArray().Single(item => item.GetProperty("tierId").GetGuid() == _chef.Account.Id);

        Assert.Multiple(() =>
        {
            Assert.That(marked.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(row.GetProperty("attendanceAbsenceDays").GetDecimal(), Is.EqualTo(1m));
            // 52 000 - 52 000 / 26.
            Assert.That(row.GetProperty("payslip").GetProperty("netAmount").GetDecimal(), Is.EqualTo(50000m));
        });
    }
}
