using System.Net;
using System.Security.Claims;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Identity;
using Chantier.Infrastructure.Persistence;
using Chantier.IntegrationTests.Support;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.DependencyInjection;
using static Chantier.IntegrationTests.Support.AuthTestHelpers;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Administration;

/// <summary>Comptes et roles (US-SOCLE-004). Base propre a la classe : la regle du dernier administrateur compte les comptes.</summary>
[TestFixture]
public class UserAndRoleAdminTests
{
    private const string Users = "/api/v1/users";
    private const string Roles = "/api/v1/roles";

    private string _database = string.Empty;
    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _admin = null!;

    [OneTimeSetUp]
    public async Task SetUp()
    {
        _database = await SqlServerFixture.CreateDatabaseAsync("admin");
        _factory = new ChantierWebApplicationFactory();
        _factory.Settings["ConnectionStrings:ChantierDb"] = _database;
        _admin = await _factory.SignInAsync(RoleNames.Admin);
    }

    [OneTimeTearDown]
    public async Task TearDown()
    {
        _factory.Dispose();
        await SqlServerFixture.DropDatabaseAsync(_database);
    }

    private static object NewUser(string userName, string role = RoleNames.ChefChantier)
        => new { userName, fullName = "Nom Fictif", roleName = role, language = "fr", phone = "0550 00 00 31" };

    private static string Unique() => "fictif." + Guid.NewGuid().ToString("N")[..8];

    private static async Task<string?> CodeAsync(HttpResponseMessage response) => (await response.JsonAsync()).GetProperty("code").GetString();

    private async Task<JsonElement> CreateAsync(string userName, string role = RoleNames.ChefChantier)
    {
        var response = await _admin.PostAsync(Users, NewUser(userName, role));
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
        return await response.JsonAsync();
    }

    [Test]
    public async Task A_new_account_signs_in_with_its_temporary_password_and_must_change_it()
    {
        var userName = Unique();
        var created = await CreateAsync(userName);
        var password = created.GetProperty("temporaryPassword").GetString()!;

        var login = await (await _factory.CreateClient().LoginAsync(userName, password, mobile: true)).JsonAsync();
        var duplicate = await _admin.PostAsync(Users, NewUser(userName.ToUpperInvariant()));

        Assert.Multiple(async () =>
        {
            Assert.That(login.GetProperty("user").GetProperty("mustChangePassword").GetBoolean(), Is.True);
            Assert.That(created.GetProperty("user").GetProperty("phone").GetString(), Is.EqualTo("0550 00 00 31"));
            Assert.That(await CodeAsync(duplicate), Is.EqualTo("IDENTIFIANT_EXISTANT"));
            Assert.That(_factory.Logs.AllText, Does.Not.Contain(password));
        });
    }

    [Test]
    public async Task Missing_role_is_refused_and_only_the_admin_manages_accounts()
    {
        var noRole = await _admin.PostAsync(Users, new { userName = Unique(), fullName = "Nom Fictif", roleName = "", language = "fr" });
        var chef = await _factory.SignInAsync(RoleNames.ChefChantier);
        var forbidden = await chef.GetAsync(Users);

        Assert.Multiple(() =>
        {
            Assert.That(noRole.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
        });
    }

    [Test]
    public async Task The_last_active_admin_can_neither_be_deactivated_nor_demoted()
    {
        var me = await (await _admin.GetAsync($"{Users}/{_admin.Account.Id}")).JsonAsync();

        var deactivate = await _admin.PostAsync($"{Users}/{_admin.Account.Id}/deactivate");
        var demote = await _admin.PutAsync(
            $"{Users}/{_admin.Account.Id}",
            new { version = me.GetProperty("version").GetString(), fullName = "Nom Fictif", roleName = RoleNames.Direction, language = "fr" });

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(deactivate), Is.EqualTo("DERNIER_ADMINISTRATEUR"));
            Assert.That(await CodeAsync(demote), Is.EqualTo("DERNIER_ADMINISTRATEUR"));
        });
    }

    [Test]
    public async Task A_role_change_makes_the_old_token_stop_working()
    {
        var target = await _factory.SignInAsync(RoleNames.ChefChantier);
        var before = await target.GetAsync(SiteBase);
        var user = await (await _admin.GetAsync($"{Users}/{target.Account.Id}")).JsonAsync();
        var body = new { version = user.GetProperty("version").GetString(), fullName = "Nom Fictif", roleName = RoleNames.ChefEquipe, language = "fr" };

        var update = await _admin.PutAsync($"{Users}/{target.Account.Id}", body);
        var after = await target.GetAsync(SiteBase);
        var stale = await _admin.PutAsync($"{Users}/{target.Account.Id}", body);

        Assert.Multiple(async () =>
        {
            Assert.That(before.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(update.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(after.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
            Assert.That(await CodeAsync(stale), Is.EqualTo("CONFLIT_VERSION"));
        });
    }

    [Test]
    public async Task Deactivation_and_password_reset_cut_access()
    {
        var userName = Unique();
        var created = await CreateAsync(userName);
        var id = created.GetProperty("user").GetProperty("id").GetGuid();
        var firstPassword = created.GetProperty("temporaryPassword").GetString()!;

        var reset = await (await _admin.PostAsync($"{Users}/{id}/reset-password")).JsonAsync();
        var newPassword = reset.GetProperty("temporaryPassword").GetString()!;
        var withOld = await _factory.CreateClient().LoginAsync(userName, firstPassword, mobile: true);
        var withNew = await _factory.CreateClient().LoginAsync(userName, newPassword, mobile: true);
        await _admin.PostAsync($"{Users}/{id}/deactivate");
        var deactivated = await _factory.CreateClient().LoginAsync(userName, newPassword, mobile: true);

        Assert.Multiple(() =>
        {
            Assert.That(withOld.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
            Assert.That(withNew.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(deactivated.StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
        });
    }

    [Test]
    public async Task A_custom_role_gets_exactly_its_permissions_and_they_apply_at_once()
    {
        var name = "Magasinier " + Guid.NewGuid().ToString("N")[..6];
        var create = await _admin.PostAsync(Roles, new { name, permissions = new[] { Permissions.SitesView } });
        var role = await create.JsonAsync();
        var account = await _factory.SignInAsync(name);
        var denied = await account.GetAsync("/api/v1/tiers");

        var update = await _admin.PutAsync(
            $"{Roles}/{role.GetProperty("id").GetGuid()}",
            new { version = role.GetProperty("version").GetString(), permissions = new[] { Permissions.SitesView, Permissions.TiersView } });
        var granted = await account.GetAsync("/api/v1/tiers");
        var duplicate = await _admin.PostAsync(Roles, new { name = name.ToUpperInvariant(), permissions = Array.Empty<string>() });

        Assert.Multiple(async () =>
        {
            Assert.That(create.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(denied.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(update.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(granted.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(await CodeAsync(duplicate), Is.EqualTo("ROLE_EXISTANT"));
        });
    }

    [Test]
    public async Task Admin_rights_are_locked_and_reserved_permissions_cannot_be_granted()
    {
        var all = await (await _admin.GetAsync(Roles)).JsonAsync();
        var admin = all.GetProperty("items").EnumerateArray().Single(role => role.GetProperty("name").GetString() == RoleNames.Admin);

        var locked = await _admin.PutAsync(
            $"{Roles}/{admin.GetProperty("id").GetGuid()}",
            new { version = admin.GetProperty("version").GetString(), permissions = Array.Empty<string>() });
        var escalation = await _admin.PostAsync(Roles, new { name = "Escalade fictive", permissions = new[] { Permissions.UsersUpdate } });

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeAsync(locked), Is.EqualTo("ROLE_VERROUILLE"));
            Assert.That(escalation.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
        });
    }

    [Test]
    public async Task A_removed_default_permission_does_not_come_back_at_startup()
    {
        await using var scope = _factory.Services.CreateAsyncScope();
        var roles = scope.ServiceProvider.GetRequiredService<RoleManager<AppRole>>();
        var role = (await roles.FindByNameAsync(RoleNames.Direction))!;
        await roles.RemoveClaimAsync(role, new Claim(Permissions.ClaimType, Permissions.PricesView));

        await scope.ServiceProvider.GetRequiredService<IdentityDbInitializer>().InitializeAsync();

        var claims = await roles.GetClaimsAsync(role);
        Assert.That(claims.Any(claim => claim.Type == Permissions.ClaimType && claim.Value == Permissions.PricesView), Is.False);
    }
}
