using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;

namespace Chantier.IntegrationTests.Materials;

/// <summary>Unites de mesure tenues en base : libelles modifiables, desactivation, droits ; les codes ne bougent jamais.</summary>
[TestFixture]
public class UnitsTests
{
    private const string Units = "/api/v1/units";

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

    private static string Text(JsonElement json, string name) => json.GetProperty(name).GetString()!;

    private async Task<List<JsonElement>> ListAsync(ApiSession session, bool includeInactive = true)
        => (await (await session.GetAsync($"{Units}?includeInactive={includeInactive}")).JsonAsync())
            .GetProperty("items").EnumerateArray().ToList();

    [Test]
    public async Task Every_role_reads_the_twelve_units_in_contract_order()
    {
        var units = await ListAsync(_chef);
        var codes = units.Select(unit => Text(unit, "code")).ToList();

        Assert.Multiple(() =>
        {
            Assert.That(codes, Is.EqualTo(new[] { "u", "ml", "m2", "m3", "kg", "t", "sac", "l", "h", "j", "pj", "ft" }));
            Assert.That(Text(units[2], "nameFr"), Is.EqualTo("Mètre carré"));
            Assert.That(Text(units[2], "symbolFr"), Is.EqualTo("m²"));
        });
    }

    [Test]
    public async Task An_admin_renames_a_unit_without_changing_its_code_and_a_stale_version_conflicts()
    {
        var tonne = (await ListAsync(_admin)).Single(unit => Text(unit, "code") == "t");
        var url = $"{Units}/{Text(tonne, "id")}";

        var renamed = await _admin.PutAsync(url, new { version = Text(tonne, "version"), nameFr = "Tonne métrique", nameAr = "طن", symbolFr = "T", symbolAr = "طن" });
        var body = await renamed.JsonAsync();
        var stale = await _admin.PutAsync(url, new { version = Text(tonne, "version"), nameFr = "Autre", symbolFr = "T" });
        var noSymbol = await _admin.PutAsync(url, new { version = Text(body, "version"), nameFr = "Tonne métrique", symbolFr = " " });
        var taken = await _admin.PutAsync(url, new { version = Text(body, "version"), nameFr = " mètre  CARRÉ ", symbolFr = "T" });
        var forbidden = await _chef.PutAsync(url, new { version = Text(body, "version"), nameFr = "Interdit", symbolFr = "T" });

        Assert.Multiple(async () =>
        {
            Assert.That(renamed.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(Text(body, "code"), Is.EqualTo("t"));
            Assert.That(Text(body, "nameFr"), Is.EqualTo("Tonne métrique"));
            Assert.That(stale.StatusCode, Is.EqualTo(HttpStatusCode.Conflict));
            Assert.That(noSymbol.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That((await taken.JsonAsync()).GetProperty("code").GetString(), Is.EqualTo("UNITE_EXISTANTE"));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }

    [Test]
    public async Task A_deactivated_unit_leaves_the_active_list_and_comes_back()
    {
        var bag = (await ListAsync(_admin)).Single(unit => Text(unit, "code") == "sac");
        var id = Text(bag, "id");

        await _admin.PostAsync($"{Units}/{id}/deactivate", new { });
        var active = await ListAsync(_chef, includeInactive: false);
        var denied = await _chef.PostAsync($"{Units}/{id}/deactivate", new { });
        await _admin.PostAsync($"{Units}/{id}/activate", new { });
        var back = await ListAsync(_chef, includeInactive: false);

        Assert.Multiple(() =>
        {
            Assert.That(active.Select(unit => Text(unit, "code")), Does.Not.Contain("sac"));
            Assert.That(denied.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(back.Select(unit => Text(unit, "code")), Does.Contain("sac"));
        });
    }
}
