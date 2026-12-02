using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Validation;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Payroll;

/// <summary>Avancement des taches et paie : au mois ou a la tache, une tache payee une seule fois.</summary>
[TestFixture]
public class PayrollTests
{
    private const string Payroll = "/api/v1/payroll";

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

    private static List<JsonElement> Items(JsonElement json) => json.GetProperty("items").EnumerateArray().ToList();

    private static decimal Number(JsonElement json, string name) => json.GetProperty(name).GetDecimal();

    private sealed record Setup(string Tasks, Guid Worker, List<Guid> Zones);

    private async Task<Setup> ArrangeAsync()
    {
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id]);
        var tier = await (await _chef.PostAsync("/api/v1/tiers", new { fullName = "Ouvrier Fictif", tradeIds = new[] { _mason } })).JsonAsync();
        var zones = new List<Guid>();
        for (var number = 1; number <= 3; number++)
        {
            var zone = await _chef.PostAsync(
                $"{SiteBase}/{site.Id}/zones", new { block = "RDC", roomType = "Classroom", roomNumber = number, area = 48.5m });
            zones.Add((await zone.JsonAsync()).GetProperty("id").GetGuid());
        }

        return new Setup($"{SiteBase}/{site.Id}/tasks", tier.GetProperty("id").GetGuid(), zones);
    }

    private async Task<JsonElement> CreateTaskAsync(Setup setup, int zone, decimal quantity, string? completedOn)
    {
        var response = await _chef.PostAsync(setup.Tasks, new
        {
            tierId = setup.Worker,
            tradeId = _mason,
            unit = "m2",
            plannedDate = "2026-10-01",
            completedOn,
            lines = new[] { new { clientId = Guid.NewGuid(), zoneId = setup.Zones[zone], quantity } },
        });
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.OK), await response.Content.ReadAsStringAsync());
        return Items(await response.JsonAsync())[0];
    }

    private Task<HttpResponseMessage> PerTaskAsync(Guid worker, decimal price, string? version = null)
        => _admin.PutAsync($"{Payroll}/workers/{worker}", new
        {
            version,
            mode = "PerTask",
            taskPayFrom = "2026-10-01",
            rates = new[] { new { tradeId = _mason, unit = "m2", unitPrice = price } },
        });

    private Task<HttpResponseMessage> SlipAsync(Guid worker, string month, decimal absenceDays = 0, decimal bonus = 0, decimal deduction = 0)
        => _admin.PostAsync($"{Payroll}/payslips", new { tierId = worker, month, absenceDays, bonus, deduction });

    private async Task<JsonElement> RowAsync(Guid worker, string month)
        => (await (await _admin.GetAsync($"{Payroll}?month={month}")).JsonAsync()).GetProperty("rows").EnumerateArray()
            .Single(row => row.GetProperty("tierId").GetGuid() == worker);

    [Test]
    public async Task Progress_starts_the_task_and_one_hundred_percent_finishes_it()
    {
        var setup = await ArrangeAsync();
        var task = await CreateTaskAsync(setup, 0, 48.5m, null);
        var url = $"{setup.Tasks}/{task.GetProperty("id").GetGuid()}/progress";

        var half = await (await _chef.PostAsync(url, new { progress = 40 })).JsonAsync();
        var invalid = await _chef.PostAsync(url, new { progress = 101 });
        var full = await (await _chef.PostAsync(url, new { progress = 100 })).JsonAsync();
        var after = await _chef.PostAsync(url, new { progress = 50 });
        var team = await _factory.SignInAsync(RoleNames.ChefEquipe);
        var forbidden = await team.PostAsync(url, new { progress = 10 });

        Assert.Multiple(async () =>
        {
            Assert.That(half.GetProperty("status").GetString(), Is.EqualTo("InProgress"));
            Assert.That(half.GetProperty("progress").GetInt32(), Is.EqualTo(40));
            Assert.That(invalid.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(full.GetProperty("status").GetString(), Is.EqualTo("Done"));
            Assert.That(full.GetProperty("progress").GetInt32(), Is.EqualTo(100));
            Assert.That(full.GetProperty("completedOn").GetString(), Is.Not.Null);
            Assert.That(
                full.GetProperty("history").EnumerateArray().Select(change => change.GetProperty("progress").GetInt32()),
                Is.EqualTo(new[] { 0, 0, 40, 100 }));
            Assert.That(await CodeAsync(after), Is.EqualTo("TRANSITION_INTERDITE"));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }

    [Test]
    public async Task A_monthly_salary_deducts_absences_and_a_paid_slip_no_longer_changes()
    {
        var setup = await ArrangeAsync();
        var settings = await _admin.PutAsync($"{Payroll}/workers/{setup.Worker}", new { mode = "Monthly", monthlySalary = 52000m });
        Assert.That(settings.StatusCode, Is.EqualTo(HttpStatusCode.OK), await settings.Content.ReadAsStringAsync());

        var created = await (await SlipAsync(setup.Worker, "2026-10", absenceDays: 1.5m, bonus: 5000m, deduction: 2000m)).JsonAsync();
        var again = await (await SlipAsync(setup.Worker, "2026-10")).JsonAsync();
        var url = $"{Payroll}/payslips/{created.GetProperty("id").GetGuid()}";
        var operationId = Guid.NewGuid();
        await _admin.PostAsync($"{Payroll}/bonus", new { month = "2026-10", amount = 1000m, operationId });
        await _admin.PostAsync($"{Payroll}/bonus", new { month = "2026-10", amount = 1000m, operationId });
        var withBonus = await (await _admin.GetAsync(url)).JsonAsync();
        var stale = await _admin.PostAsync($"{url}/pay", new { version = created.GetProperty("version").GetString(), paidOn = "2026-11-01" });
        var paid = await (await _admin.PostAsync(
            $"{url}/pay", new { version = withBonus.GetProperty("version").GetString(), paidOn = "2026-11-01" })).JsonAsync();
        var update = await _admin.PutAsync(url, new { version = paid.GetProperty("version").GetString(), bonus = 1m });
        var delete = await _admin.DeleteAsync(url);
        var month = await (await _admin.GetAsync($"{Payroll}?month=2026-10")).JsonAsync();
        var chef = await _chef.GetAsync($"{Payroll}?month=2026-10");
        var future = await SlipAsync(setup.Worker, "2099-01");
        var tooMuch = await SlipAsync(setup.Worker, "2026-09", deduction: 900000m);

        Assert.Multiple(async () =>
        {
            // 52 000 / 26 = 2 000 par jour.
            Assert.That(Number(created, "absenceAmount"), Is.EqualTo(3000m));
            Assert.That(Number(created, "netAmount"), Is.EqualTo(52000m));
            Assert.That(again.GetProperty("id").GetGuid(), Is.EqualTo(created.GetProperty("id").GetGuid()));
            Assert.That(Number(withBonus, "netAmount"), Is.EqualTo(53000m));
            Assert.That(stale.StatusCode, Is.EqualTo(HttpStatusCode.Conflict));
            Assert.That(paid.GetProperty("isPaid").GetBoolean(), Is.True);
            Assert.That(await CodeAsync(update), Is.EqualTo("FICHE_PAYEE"));
            Assert.That(await CodeAsync(delete), Is.EqualTo("FICHE_PAYEE"));
            Assert.That(Number(month, "paid"), Is.GreaterThanOrEqualTo(53000m));
            Assert.That(chef.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(await CodeAsync(future), Is.EqualTo("DATE_INVALIDE"));
            Assert.That(await CodeAsync(tooMuch), Is.EqualTo("MONTANT_INVALIDE"));
        });
    }

    [Test]
    public async Task Piecework_pays_each_finished_task_once_at_the_workers_price()
    {
        var setup = await ArrangeAsync();
        var first = await CreateTaskAsync(setup, 0, 48.5m, "2026-10-10");
        await CreateTaskAsync(setup, 1, 10.25m, "2026-10-20");
        await CreateTaskAsync(setup, 2, 99m, null);

        var notConfigured = await SlipAsync(setup.Worker, "2026-10");
        await _admin.PutAsync($"{Payroll}/workers/{setup.Worker}", new { mode = "PerTask", taskPayFrom = "2026-10-01" });
        var noPrice = await SlipAsync(setup.Worker, "2026-10");
        var settings = await (await _admin.GetAsync($"{Payroll}/workers/{setup.Worker}")).JsonAsync();
        var priced = await PerTaskAsync(setup.Worker, 350.55m, settings.GetProperty("version").GetString());
        Assert.That(priced.StatusCode, Is.EqualTo(HttpStatusCode.OK), await priced.Content.ReadAsStringAsync());
        var pending = await RowAsync(setup.Worker, "2026-10");

        var created = await SlipAsync(setup.Worker, "2026-10");
        var slip = await created.JsonAsync();
        var url = $"{Payroll}/payslips/{slip.GetProperty("id").GetGuid()}";
        var taskUrl = $"{setup.Tasks}/{first.GetProperty("id").GetGuid()}";
        var cancelPaid = await _chef.PostAsync($"{taskUrl}/cancel", new { reason = "Erreur de saisie" });
        var listed = await (await _chef.GetAsync(setup.Tasks)).JsonAsync();

        // Un travail d'octobre saisi apres le paiement part sur la fiche de novembre.
        await _admin.PostAsync($"{url}/pay", new { version = slip.GetProperty("version").GetString(), paidOn = "2026-11-01" });
        await CreateTaskAsync(setup, 2, 20m, "2026-10-28");
        var november = await (await SlipAsync(setup.Worker, "2026-11")).JsonAsync();
        var novemberUrl = $"{Payroll}/payslips/{november.GetProperty("id").GetGuid()}";
        var removed = await _admin.DeleteAsync(novemberUrl);
        var afterRemove = await RowAsync(setup.Worker, "2026-11");
        var recreated = await (await SlipAsync(setup.Worker, "2026-11")).JsonAsync();
        // Modifier la fiche ne change pas ses taches.
        await CreateTaskAsync(setup, 0, 2m, "2026-10-29");
        var updated = await (await _admin.PutAsync(
            $"{Payroll}/payslips/{recreated.GetProperty("id").GetGuid()}",
            new { version = recreated.GetProperty("version").GetString() })).JsonAsync();

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(notConfigured), Is.EqualTo("PAIE_NON_CONFIGUREE"));
            Assert.That(await CodeAsync(noPrice), Is.EqualTo("TARIF_MANQUANT"));
            Assert.That(settings.GetProperty("missingRates").GetArrayLength(), Is.EqualTo(1));
            Assert.That(pending.GetProperty("pendingTaskCount").GetInt32(), Is.EqualTo(2));
            // 48,5 x 350,55 = 17 001,675 -> 17 001,68 ; 10,25 x 350,55 = 3 593,1375 -> 3 593,14.
            Assert.That(Number(pending, "pendingAmount"), Is.EqualTo(20594.82m));
            Assert.That(Number(slip, "netAmount"), Is.EqualTo(20594.82m));
            Assert.That(slip.GetProperty("lines").GetArrayLength(), Is.EqualTo(2));
            Assert.That(await CodeAsync(cancelPaid), Is.EqualTo("TACHE_DEJA_PAYEE"));
            Assert.That(Items(listed).Count(task => task.GetProperty("inPayslip").GetBoolean()), Is.EqualTo(2));
            Assert.That(Number(november, "netAmount"), Is.EqualTo(7011m));
            Assert.That(removed.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(afterRemove.GetProperty("pendingTaskCount").GetInt32(), Is.EqualTo(1));
            Assert.That(Number(recreated, "netAmount"), Is.EqualTo(7011m));
            Assert.That(Number(updated, "netAmount"), Is.EqualTo(7011m));
            Assert.That(updated.GetProperty("lines").GetArrayLength(), Is.EqualTo(1));
        });
    }

    private Task<HttpResponseMessage> ChooseAsync(
        Guid worker, string month, string? version, string? slipVersion, params object[] tasks)
        => _admin.PutAsync($"{Payroll}/workers/{worker}", new
        {
            version,
            mode = "PerTask",
            taskPayFrom = "2026-10-01",
            payment = new { month, slipVersion, tasks },
        });

    private async Task<JsonElement> TasksOfAsync(Guid worker, string month)
        => await (await _admin.GetAsync($"{Payroll}/workers/{worker}/tasks?month={month}")).JsonAsync();

    [Test]
    public async Task A_task_is_paid_in_shares_up_to_its_progress_and_keeps_its_history()
    {
        // La tache est terminee « aujourd'hui » : le reste est du sur le mois en cours, quelle que soit la date d'execution du test.
        var today = AlgeriaDate.Today(_factory.Time);
        var currentMonth = MonthText.Of(today);
        var setup = await ArrangeAsync();
        var task = await CreateTaskAsync(setup, 0, 10.5m, null);
        var taskId = task.GetProperty("id").GetGuid();
        var progressUrl = $"{setup.Tasks}/{taskId}/progress";

        // 60 % d'avancement saisi depuis la paie, 50 % du salaire sur la fiche d'octobre. 10,5 x 333,33 = 3 499,965.
        var first = await ChooseAsync(
            setup.Worker, "2026-10", null, null, new { taskId, unitPrice = 333.33m, progress = 60, percent = 50 });
        Assert.That(first.StatusCode, Is.EqualTo(HttpStatusCode.OK), await first.Content.ReadAsStringAsync());
        var settingsVersion = (await first.JsonAsync()).GetProperty("version").GetString();
        var october = await TasksOfAsync(setup.Worker, "2026-10");
        var slipId = (await RowAsync(setup.Worker, "2026-10")).GetProperty("payslip").GetProperty("id").GetGuid();
        var lowered = await _chef.PostAsync(progressUrl, new { progress = 40 });
        // La fiche existe : la remplacer sans sa version est refuse.
        var stale = await ChooseAsync(setup.Worker, "2026-10", settingsVersion, null);
        var slip = await (await _admin.GetAsync($"{Payroll}/payslips/{slipId}")).JsonAsync();
        await _admin.PostAsync(
            $"{Payroll}/payslips/{slipId}/pay", new { version = slip.GetProperty("version").GetString(), paidOn = "2026-11-01" });
        var afterPay = Items(await (await _chef.GetAsync(setup.Tasks)).JsonAsync()).Single();
        var settings = await (await _admin.GetAsync($"{Payroll}/workers/{setup.Worker}")).JsonAsync();
        var version = settings.GetProperty("version").GetString();

        var tooMuch = await ChooseAsync(setup.Worker, currentMonth, version, null, new { taskId, unitPrice = 333.33m, percent = 20 });
        var paidSlip = await ChooseAsync(setup.Worker, "2026-10", version, null);
        var done = await _chef.PostAsync(progressUrl, new { progress = 100 });
        Assert.That(done.StatusCode, Is.EqualTo(HttpStatusCode.OK), await done.Content.ReadAsStringAsync());
        // Termine aujourd'hui : le reste est du sur le mois en cours.
        var pending = await RowAsync(setup.Worker, currentMonth);
        var rest = await (await SlipAsync(setup.Worker, currentMonth)).JsonAsync();
        var restUrl = $"{Payroll}/payslips/{rest.GetProperty("id").GetGuid()}";
        await _admin.PostAsync($"{restUrl}/pay", new { version = rest.GetProperty("version").GetString(), paidOn = today.ToString("yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture) });
        var history = Items(await TasksOfAsync(setup.Worker, currentMonth)).Single();

        Assert.Multiple(async () =>
        {
            var chosen = Items(october).Single();
            Assert.That(chosen.GetProperty("progress").GetInt32(), Is.EqualTo(60));
            Assert.That(chosen.GetProperty("paidPercent").GetInt32(), Is.Zero);
            Assert.That(Number(chosen.GetProperty("onPayslip"), "amount"), Is.EqualTo(1749.98m));
            Assert.That(await CodeAsync(lowered), Is.EqualTo("POURCENTAGE_INVALIDE"));
            Assert.That(stale.StatusCode, Is.EqualTo(HttpStatusCode.Conflict));
            Assert.That(afterPay.GetProperty("paidPercent").GetInt32(), Is.EqualTo(50));
            Assert.That(await CodeAsync(tooMuch), Is.EqualTo("POURCENTAGE_INVALIDE"));
            Assert.That(await CodeAsync(paidSlip), Is.EqualTo("FICHE_PAYEE"));
            // Le reste, au prix du premier acompte : 3 499,97 - 1 749,98.
            Assert.That(Number(pending, "pendingAmount"), Is.EqualTo(1749.99m));
            Assert.That(Number(rest, "netAmount"), Is.EqualTo(1749.99m));
            Assert.That(history.GetProperty("paidPercent").GetInt32(), Is.EqualTo(100));
            Assert.That(history.GetProperty("isPaid").GetBoolean(), Is.True);
            Assert.That(
                history.GetProperty("history").EnumerateArray().Select(payment => payment.GetProperty("percent").GetInt32()),
                Is.EqualTo(new[] { 50, 50 }));
        });
    }

    [Test]
    public async Task Removing_every_task_from_a_slip_frees_them_and_refused_tasks_change_nothing()
    {
        var setup = await ArrangeAsync();
        var taskId = (await CreateTaskAsync(setup, 0, 10m, "2026-10-10")).GetProperty("id").GetGuid();

        var refused = await ChooseAsync(setup.Worker, "2026-10", null, null, new { taskId, unitPrice = 100m, percent = 101 });
        var unchanged = await (await _admin.GetAsync($"{Payroll}/workers/{setup.Worker}")).JsonAsync();
        var created = await ChooseAsync(setup.Worker, "2026-10", null, null, new { taskId, unitPrice = 100m, percent = 30 });
        var version = (await created.JsonAsync()).GetProperty("version").GetString();
        var slipVersion = (await TasksOfAsync(setup.Worker, "2026-10")).GetProperty("slipVersion").GetString();
        var emptied = await ChooseAsync(setup.Worker, "2026-10", version, slipVersion);
        Assert.That(emptied.StatusCode, Is.EqualTo(HttpStatusCode.OK), await emptied.Content.ReadAsStringAsync());
        var after = await TasksOfAsync(setup.Worker, "2026-10");
        var row = await RowAsync(setup.Worker, "2026-10");

        Assert.Multiple(() =>
        {
            Assert.That(refused.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(unchanged.GetProperty("mode").ValueKind, Is.EqualTo(JsonValueKind.Null));
            Assert.That(Items(after).Single().GetProperty("onPayslip").ValueKind, Is.EqualTo(JsonValueKind.Null));
            Assert.That(after.GetProperty("slipVersion").GetString(), Is.Not.EqualTo(slipVersion));
            Assert.That(Number(row.GetProperty("payslip"), "netAmount"), Is.Zero);
        });
    }

    [Test]
    public async Task Generation_creates_missing_slips_and_reports_who_cannot_be_paid()
    {
        var monthly = await ArrangeAsync();
        var unpriced = await ArrangeAsync();
        await _admin.PutAsync($"{Payroll}/workers/{monthly.Worker}", new { mode = "Monthly", monthlySalary = 40000m });
        await _admin.PutAsync($"{Payroll}/workers/{unpriced.Worker}", new { mode = "PerTask", taskPayFrom = "2026-08-01" });
        await CreateTaskAsync(unpriced, 0, 5m, "2026-08-10");

        var first = await (await _admin.PostAsync($"{Payroll}/generate", new { month = "2026-08" })).JsonAsync();
        var second = await (await _admin.PostAsync($"{Payroll}/generate", new { month = "2026-08" })).JsonAsync();
        var row = await RowAsync(monthly.Worker, "2026-08");

        Assert.Multiple(() =>
        {
            Assert.That(first.GetProperty("createdCount").GetInt32(), Is.GreaterThanOrEqualTo(1));
            Assert.That(second.GetProperty("createdCount").GetInt32(), Is.Zero);
            Assert.That(
                first.GetProperty("skipped").EnumerateArray().Single(skip => skip.GetProperty("tierId").GetGuid() == unpriced.Worker)
                    .GetProperty("reason").GetString(),
                Is.EqualTo("MissingRate"));
            Assert.That(Number(row.GetProperty("payslip"), "netAmount"), Is.EqualTo(40000m));
        });
    }
}
