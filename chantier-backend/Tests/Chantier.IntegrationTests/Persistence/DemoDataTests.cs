using Chantier.Core.Entities.Identity;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.SeedData.Demo;
using Chantier.IntegrationTests.Support;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using static Chantier.IntegrationTests.Support.AuthTestHelpers;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Persistence;

/// <summary>CT-3, CT-16, US-SOCLE-018 : comptes de demonstration, relancables, jamais hors developpement, sans aucun chantier. Une base par test : les comptes sont exacts.</summary>
[TestFixture]
public class DemoDataTests
{
    private readonly List<string> _databases = [];

    [OneTimeTearDown]
    public async Task DropDatabases()
    {
        foreach (var database in _databases)
        {
            await SqlServerFixture.DropDatabaseAsync(database);
        }
    }

    private async Task<ChantierWebApplicationFactory> StartAsync(bool demo = true, string environment = "Development", Action<Dictionary<string, string?>>? settings = null)
    {
        var connection = await SqlServerFixture.CreateDatabaseAsync("demo");
        _databases.Add(connection);

        var factory = new ChantierWebApplicationFactory { EnvironmentName = environment };
        factory.Settings["ConnectionStrings:ChantierDb"] = connection;
        if (demo)
        {
            factory.Settings[DemoDataSeeder.EnabledKey] = "true";
        }

        settings?.Invoke(factory.Settings);
        _ = factory.Server; // migration + amorcage + donnees de demonstration
        return factory;
    }

    private static string DemoPassword(ChantierWebApplicationFactory factory)
        => factory.Services.GetRequiredService<IConfiguration>()[DemoDataSeeder.PasswordKey]!;

    private static async Task<(int Sites, int Zones, int Members, int DemoUsers, int Users)> CountsAsync(ChantierWebApplicationFactory factory)
    {
        await using var scope = factory.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
        return (
            await db.Sites.CountAsync(),
            await db.Zones.CountAsync(),
            await db.SiteMembers.CountAsync(),
            await db.Users.CountAsync(user => user.UserName!.EndsWith(".dev")),
            await db.Users.CountAsync());
    }

    private static async Task<ApiSession> SignInDemoAsync(ChantierWebApplicationFactory factory, string userName)
    {
        var account = DemoData.Accounts.Single(candidate => candidate.UserName == userName);
        return await factory.SignInAsync(new TestAccount(Guid.Empty, userName, DemoPassword(factory), account.FullName, account.Phone, account.Role));
    }

    private static async Task<List<string>> SiteCodesOfAsync(ApiSession session)
    {
        var response = await session.GetAsync($"{SiteBase}?includeArchived=true&pageSize=200");
        return (await response.JsonAsync()).GetProperty("items").Strings("code").Order().ToList();
    }

    [Test]
    public async Task Loading_creates_the_8_accounts_and_no_site_zone_nor_assignment()
    {
        using var factory = await StartAsync();

        Assert.That(await CountsAsync(factory), Is.EqualTo((0, 0, 0, 8, 8)));
    }

    [Test]
    public async Task Loading_twice_creates_no_duplicate()
    {
        using var factory = await StartAsync();
        var first = await CountsAsync(factory);

        await DatabaseInitializer.InitializeAsync(factory.Services);
        await DatabaseInitializer.InitializeAsync(factory.Services);
        var third = await CountsAsync(factory);

        Assert.That(third, Is.EqualTo(first), "CA-018.2 : trois chargements, mêmes totaux.");
    }

    [Test]
    public async Task A_second_host_on_the_same_database_adds_nothing()
    {
        using var first = await StartAsync();
        var before = await CountsAsync(first);
        var connection = first.Settings["ConnectionStrings:ChantierDb"]!;

        using var second = new ChantierWebApplicationFactory();
        second.Settings["ConnectionStrings:ChantierDb"] = connection;
        second.Settings[DemoDataSeeder.EnabledKey] = "true";
        _ = second.Server;

        Assert.That(await CountsAsync(second), Is.EqualTo(before));
    }

    [Test]
    public async Task An_account_changed_by_hand_is_never_reset()
    {
        using var factory = await StartAsync();
        await using (var scope = factory.Services.CreateAsyncScope())
        {
            var users = scope.ServiceProvider.GetRequiredService<UserManager<AppUser>>();
            var user = await users.FindByNameAsync("chef.dev");
            user!.FullName = "Nom modifié à la main";
            await users.UpdateAsync(user);
            await users.ChangePasswordAsync(user, DemoPassword(factory), "Autre-Mot-De-Passe-9");
        }

        var before = await CountsAsync(factory);
        await DatabaseInitializer.InitializeAsync(factory.Services);

        await using var verification = factory.Services.CreateAsyncScope();
        var manager = verification.ServiceProvider.GetRequiredService<UserManager<AppUser>>();
        var edited = await manager.FindByNameAsync("chef.dev");
        Assert.Multiple(async () =>
        {
            Assert.That(await CountsAsync(factory), Is.EqualTo(before));
            Assert.That(edited!.FullName, Is.EqualTo("Nom modifié à la main"));
            Assert.That(await manager.CheckPasswordAsync(edited, "Autre-Mot-De-Passe-9"), Is.True, "Un mot de passe changé n'est pas réinitialisé.");
        });
    }

    [Test]
    public async Task The_eight_accounts_have_the_roles_and_the_fictitious_phones_of_the_table()
    {
        using var factory = await StartAsync();
        await using var scope = factory.Services.CreateAsyncScope();
        var users = scope.ServiceProvider.GetRequiredService<UserManager<AppUser>>();

        var actual = new List<(string UserName, string FullName, string Role, string? Phone, bool Active, bool MustChange)>();
        foreach (var account in DemoData.Accounts)
        {
            var user = await users.FindByNameAsync(account.UserName);
            actual.Add((account.UserName, user!.FullName, (await users.GetRolesAsync(user)).Single(), user.PhoneNumber, user.IsActive, user.MustChangePassword));
        }

        Assert.Multiple(() =>
        {
            Assert.That(actual.Select(account => (account.UserName, account.FullName, account.Role)), Is.EqualTo(new[]
            {
                ("admin.dev", "Farid L.", "Admin"),
                ("direction.dev", "Meriem S.", "Direction"),
                ("conducteur.dev", "Slimane H.", "ConducteurTravaux"),
                ("achats.dev", "Amel R.", "Achats"),
                ("chef.dev", "Mourad B.", "ChefChantier"),
                ("equipe.dev", "Toufik G.", "ChefEquipe"),
                ("nonaffecte.dev", "Nadia Z.", "ChefChantier"),
                ("chef2.dev", "Karim Z.", "ChefChantier"),
            }));
            Assert.That(actual.Select(account => account.Phone), Is.EqualTo(Enumerable.Range(11, 8).Select(number => $"0550 00 00 {number}")));
            Assert.That(actual.All(account => account.Active && !account.MustChange), Is.True);
        });
    }

    [Test]
    public async Task Each_demo_account_signs_in_and_finds_no_site()
    {
        using var factory = await StartAsync();

        foreach (var account in DemoData.Accounts)
        {
            var session = await SignInDemoAsync(factory, account.UserName);
            Assert.That(await SiteCodesOfAsync(session), Is.Empty, account.UserName);
        }
    }

    [Test]
    public async Task Demo_data_is_off_by_default_even_in_development()
    {
        using var factory = await StartAsync(demo: false);

        var counts = await CountsAsync(factory);

        Assert.That((counts.Sites, counts.Users), Is.EqualTo((0, 0)));
    }

    [Test]
    public async Task Demo_data_is_never_loaded_outside_development_even_when_requested()
    {
        using var factory = await StartAsync(demo: true, environment: "Production");

        var counts = await CountsAsync(factory);

        Assert.Multiple(() =>
        {
            Assert.That((counts.Sites, counts.Zones, counts.DemoUsers, counts.Users), Is.EqualTo((0, 0, 0, 0)), "Aucun compte .dev en production.");
            Assert.That(factory.Logs.AllText.Contains("Seed:Demo est ignoré", StringComparison.Ordinal), Is.True, "L'oubli est signalé dans le journal.");
        });
    }

    [Test]
    public async Task Loading_without_a_password_fails_clearly_and_creates_nothing()
    {
        var connection = await SqlServerFixture.CreateDatabaseAsync("demo");
        _databases.Add(connection);
        var factory = new ChantierWebApplicationFactory();
        factory.Settings["ConnectionStrings:ChantierDb"] = connection;
        factory.Settings[DemoDataSeeder.EnabledKey] = "true";
        factory.Settings[DemoDataSeeder.PasswordKey] = "";

        var failure = Assert.Throws<InvalidOperationException>(() => _ = factory.Server);

        Assert.That(failure!.Message, Does.Contain(DemoDataSeeder.PasswordKey));
        factory.Settings[DemoDataSeeder.EnabledKey] = "false";
        using var clean = new ChantierWebApplicationFactory();
        clean.Settings["ConnectionStrings:ChantierDb"] = connection;
        _ = clean.Server;
        Assert.That((await CountsAsync(clean)).Users, Is.Zero);
        factory.Dispose();
    }

    [Test]
    public async Task A_password_refused_by_the_policy_is_reported_without_echoing_it()
    {
        var connection = await SqlServerFixture.CreateDatabaseAsync("demo");
        _databases.Add(connection);
        using var factory = new ChantierWebApplicationFactory();
        factory.Settings["ConnectionStrings:ChantierDb"] = connection;
        factory.Settings[DemoDataSeeder.EnabledKey] = "true";
        factory.Settings[DemoDataSeeder.PasswordKey] = "abc";

        var failure = Assert.Throws<InvalidOperationException>(() => _ = factory.Server);

        Assert.Multiple(() =>
        {
            Assert.That(failure!.Message, Does.Contain("PasswordTooShort"));
            Assert.That(failure.Message, Does.Not.Contain("abc"));
        });
        await Task.CompletedTask;
    }

    [Test]
    public async Task Demo_loading_writes_no_account_name_nor_password_in_the_logs()
    {
        using var factory = await StartAsync();

        var everything = factory.Logs.AllText;

        Assert.Multiple(() =>
        {
            Assert.That(everything, Does.Contain("Données de démonstration"));
            Assert.That(everything, Does.Not.Contain(DemoPassword(factory)));
            foreach (var account in DemoData.Accounts)
            {
                Assert.That(everything, Does.Not.Contain(account.UserName), account.UserName);
                Assert.That(everything, Does.Not.Contain(account.Phone), account.UserName);
            }
        });
    }

    [Test]
    public void No_demo_password_is_written_in_the_base_configuration_nor_in_the_code()
    {
        var root = new DirectoryInfo(AppContext.BaseDirectory);
        while (root is not null && !File.Exists(Path.Combine(root.FullName, "Chantier.sln")))
        {
            root = root.Parent;
        }

        Assert.That(root, Is.Not.Null);
        var baseSettings = File.ReadAllText(Path.Combine(root!.FullName, "WebApi", "Chantier.WebApi", "appsettings.json"));
        var seeder = File.ReadAllText(Path.Combine(root.FullName, "Core", "Chantier.Infrastructure", "SeedData", "Demo", "DemoDataSeeder.cs"));
        var data = File.ReadAllText(Path.Combine(root.FullName, "Core", "Chantier.Infrastructure", "SeedData", "Demo", "DemoData.cs"));

        Assert.Multiple(() =>
        {
            Assert.That(baseSettings, Does.Not.Contain("Seed"), "appsettings.json (utilisé partout) ne porte aucune donnée de démonstration.");
            Assert.That(seeder + data, Does.Not.Contain("Demo-Chantier"), "Le mot de passe de développement n'est pas dans le code.");
        });
    }
}
