using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Sites;

/// <summary>Types de local tenus en base : creation, renommage, desactivation, suppression et controle sur les zones.</summary>
[TestFixture]
public class RoomTypesTests
{
    private const string RoomTypes = "/api/v1/room-types";

    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _conducteur = null!;
    private ApiSession _chef = null!;

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _factory = new ChantierWebApplicationFactory();
        _conducteur = await _factory.SignInAsync(RoleNames.ConducteurTravaux);
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private static async Task<string?> CodeAsync(HttpResponseMessage response) => (await response.JsonAsync()).GetProperty("code").GetString();

    private async Task<List<JsonElement>> ListAsync(bool includeInactive = true)
        => (await (await _chef.GetAsync($"{RoomTypes}?includeInactive={includeInactive}")).JsonAsync())
            .GetProperty("items").EnumerateArray().ToList();

    private async Task<JsonElement> CreateAsync(string name)
    {
        var response = await _conducteur.PostAsync(RoomTypes, new { nameFr = name, nameAr = "مخبر" });
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
        return await response.JsonAsync();
    }

    private static string Text(JsonElement json, string name) => json.GetProperty(name).GetString()!;

    [Test]
    public async Task The_default_types_exist_and_other_comes_last()
    {
        var types = await ListAsync();
        var codes = types.Select(type => Text(type, "code")).ToList();

        Assert.Multiple(() =>
        {
            Assert.That(codes, Does.Contain("Classroom").And.Contain("Facade"));
            Assert.That(codes[^1], Is.EqualTo("Other"));
            Assert.That(types.Single(type => Text(type, "code") == "Classroom").GetProperty("isSystem").GetBoolean(), Is.True);
        });
    }

    [Test]
    public async Task A_new_type_serves_on_zones_keeps_its_code_when_renamed_and_is_deleted_only_when_unused()
    {
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id]);
        var zones = $"{SiteBase}/{site.Id}/zones";
        var type = await CreateAsync("Laboratoire fictif");
        var url = $"{RoomTypes}/{Text(type, "id")}";
        var duplicate = await _conducteur.PostAsync(RoomTypes, new { nameFr = "  laboratoire  FICTIF " });
        var renamed = await (await _conducteur.PutAsync(url, new { version = Text(type, "version"), nameFr = "Salle de sciences" })).JsonAsync();
        // L'ancien nom redevient libre ; son code reste pris, le nouveau type recoit un code numerote.
        var again = await CreateAsync("Laboratoire fictif");
        var zone = await _chef.PostAsync(zones, new { block = "RDC", roomType = "laboratoire fictif", roomNumber = 1 });
        var zoneBody = await zone.JsonAsync();
        var used = await _conducteur.DeleteAsync(url);
        var unused = await _conducteur.DeleteAsync($"{RoomTypes}/{Text(again, "id")}");
        var system = await _conducteur.DeleteAsync(
            $"{RoomTypes}/{Text((await ListAsync()).Single(item => Text(item, "code") == "Corridor"), "id")}");
        var unknown = await _chef.PostAsync(zones, new { block = "RDC", roomType = "Laboratoire fictif 2" });
        var forbidden = await _chef.PostAsync(RoomTypes, new { nameFr = "Interdit" });

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(duplicate), Is.EqualTo("TYPE_LOCAL_EXISTANT"));
            Assert.That(Text(renamed, "code"), Is.EqualTo("Laboratoire fictif"));
            Assert.That(Text(renamed, "nameFr"), Is.EqualTo("Salle de sciences"));
            Assert.That(Text(again, "code"), Is.EqualTo("Laboratoire fictif 2"));
            Assert.That(zone.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(Text(zoneBody, "roomType"), Is.EqualTo("Laboratoire fictif"));
            Assert.That(await CodeAsync(used), Is.EqualTo("TYPE_LOCAL_UTILISE"));
            Assert.That(unused.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(await CodeAsync(system), Is.EqualTo("TYPE_LOCAL_UTILISE"));
            Assert.That(unknown.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }

    [Test]
    public async Task A_deactivated_type_is_no_longer_accepted_but_stays_on_its_zones()
    {
        var site = await _factory.SeedSiteAsync(members: [_chef.Account.Id]);
        var zones = $"{SiteBase}/{site.Id}/zones";
        var type = await CreateAsync("Atelier fictif");
        var created = await (await _chef.PostAsync(zones, new { block = "RDC", roomType = "Atelier fictif", roomNumber = 1 })).JsonAsync();
        await _conducteur.PostAsync($"{RoomTypes}/{Text(type, "id")}/deactivate", new { });

        var refused = await _chef.PostAsync(zones, new { block = "RDC", roomType = "Atelier fictif", roomNumber = 2 });
        var kept = await _chef.PutAsync(
            $"{zones}/{Text(created, "id")}",
            new { version = Text(created, "version"), block = "R+1", roomType = "Atelier fictif", roomNumber = 1 });
        var active = await ListAsync(includeInactive: false);
        var other = (await ListAsync()).Single(item => Text(item, "code") == "Other");
        var otherRefused = await _conducteur.PostAsync($"{RoomTypes}/{Text(other, "id")}/deactivate", new { });

        Assert.Multiple(async () =>
        {
            Assert.That(refused.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(kept.StatusCode, Is.EqualTo(HttpStatusCode.OK), await kept.Content.ReadAsStringAsync());
            Assert.That(active.Select(item => Text(item, "code")), Does.Not.Contain("Atelier fictif"));
            Assert.That(await CodeAsync(otherRefused), Is.EqualTo("TYPE_LOCAL_UTILISE"));
        });
    }
}
