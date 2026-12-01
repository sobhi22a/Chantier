using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Sites;

/// <summary>Types d'ouvrage tenus en base : creation, controle sur les chantiers, desactivation et suppression.</summary>
[TestFixture]
public class SiteTypesTests
{
    private const string SiteTypes = "/api/v1/site-types";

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

    private static async Task<string?> CodeAsync(HttpResponseMessage response) => (await response.JsonAsync()).GetProperty("code").GetString();

    private static string Text(JsonElement json, string name) => json.GetProperty(name).GetString()!;

    private async Task<List<JsonElement>> ListAsync()
        => (await (await _chef.GetAsync($"{SiteTypes}?includeInactive=true")).JsonAsync()).GetProperty("items").EnumerateArray().ToList();

    private static object NewSite(string code, string type) => new
    {
        code,
        name = "Chantier fictif",
        type,
        wilaya = "Blida",
        commune = "Boufarik",
        owner = "Maître d'ouvrage fictif",
    };

    [Test]
    public async Task A_new_type_serves_on_sites_and_is_deleted_only_when_unused()
    {
        var defaults = (await ListAsync()).Select(type => Text(type, "code")).ToList();
        var created = await _admin.PostAsync(SiteTypes, new { nameFr = "Mosquée fictive" });
        var type = await created.JsonAsync();
        var url = $"{SiteTypes}/{Text(type, "id")}";
        var duplicate = await _admin.PostAsync(SiteTypes, new { nameFr = "mosquee  FICTIVE" });
        var suggestion = await (await _admin.GetAsync(
            $"{SiteBase}/code-suggestion?type={Uri.EscapeDataString("Mosquée fictive")}&name=Nord")).JsonAsync();
        var site = await _admin.PostAsync(SiteBase, NewSite("CH-MOS-NO", "Mosquée fictive"));
        var siteBody = await site.JsonAsync();
        var unknown = await _admin.PostAsync(SiteBase, NewSite("CH-MOS-SU", "Inconnu"));
        var used = await _admin.DeleteAsync(url);
        await _admin.PostAsync($"{url}/deactivate");
        var refused = await _admin.PostAsync(SiteBase, NewSite("CH-MOS-ES", "Mosquée fictive"));
        var system = await _admin.DeleteAsync(
            $"{SiteTypes}/{Text((await ListAsync()).Single(item => Text(item, "code") == "Housing"), "id")}");
        var forbidden = await _chef.PostAsync(SiteTypes, new { nameFr = "Interdit" });

        Assert.Multiple(async () =>
        {
            Assert.That(defaults, Is.SupersetOf(new[] { "School", "Housing", "PublicFacility", "Other" }));
            Assert.That(created.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(await CodeAsync(duplicate), Is.EqualTo("TYPE_OUVRAGE_EXISTANT"));
            Assert.That(Text(suggestion, "code"), Is.EqualTo("CH-MOS-NO"));
            Assert.That(site.StatusCode, Is.EqualTo(HttpStatusCode.Created), siteBody.ToString());
            Assert.That(Text(siteBody, "type"), Is.EqualTo("Mosquée fictive"));
            Assert.That(unknown.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(await CodeAsync(used), Is.EqualTo("TYPE_OUVRAGE_UTILISE"));
            Assert.That(refused.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(await CodeAsync(system), Is.EqualTo("TYPE_OUVRAGE_UTILISE"));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }
}
