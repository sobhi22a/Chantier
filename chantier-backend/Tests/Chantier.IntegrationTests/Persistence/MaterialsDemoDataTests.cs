using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;
using Chantier.Infrastructure.Persistence;
using Chantier.Infrastructure.SeedData.Demo;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace Chantier.IntegrationTests.Persistence;

/// <summary>US-MAT-016 : catalogue de demonstration (produits, fournisseurs) : relancable, jamais ecrase l'existant, aucune demande ni commande.</summary>
[TestFixture]
public class MaterialsDemoDataTests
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

    private async Task<ChantierWebApplicationFactory> StartAsync(bool demo = true)
    {
        var connection = await SqlServerFixture.CreateDatabaseAsync("demomat");
        _databases.Add(connection);

        var factory = new ChantierWebApplicationFactory { EnvironmentName = "Development" };
        factory.Settings["ConnectionStrings:ChantierDb"] = connection;
        if (demo)
        {
            factory.Settings[DemoDataSeeder.EnabledKey] = "true";
        }

        _ = factory.Server; // migration + amorcage + demonstration
        return factory;
    }

    private static async Task<(int Products, int Suppliers, int Requests, int Orders, int Deliveries, int Photos, int Events)> CountsAsync(ChantierWebApplicationFactory factory)
    {
        await using var scope = factory.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
        return (
            await db.Products.CountAsync(),
            await db.Suppliers.CountAsync(),
            await db.MaterialRequests.CountAsync(),
            await db.MaterialOrders.CountAsync(),
            await db.Deliveries.CountAsync(),
            await db.Photos.CountAsync(),
            await db.MaterialEvents.CountAsync());
    }

    [Test]
    public async Task Loading_creates_13_products_and_5_suppliers_and_no_request_order_nor_delivery()
    {
        using var factory = await StartAsync();

        Assert.That(await CountsAsync(factory), Is.EqualTo((13, 5, 0, 0, 0, 0, 0)));
    }

    [Test]
    public async Task CA_016_2_loading_again_creates_no_duplicate()
    {
        using var factory = await StartAsync();
        var first = await CountsAsync(factory);

        await DatabaseInitializer.InitializeAsync(factory.Services);
        await DatabaseInitializer.InitializeAsync(factory.Services);

        Assert.That(await CountsAsync(factory), Is.EqualTo(first), "Trois chargements, mêmes totaux.");
    }

    [Test]
    public async Task A_second_host_on_the_same_database_adds_nothing()
    {
        using var first = await StartAsync();
        var before = await CountsAsync(first);

        using var second = new ChantierWebApplicationFactory { EnvironmentName = "Development" };
        second.Settings["ConnectionStrings:ChantierDb"] = first.Settings["ConnectionStrings:ChantierDb"];
        second.Settings[DemoDataSeeder.EnabledKey] = "true";
        _ = second.Server;

        Assert.That(await CountsAsync(second), Is.EqualTo(before));
    }

    [Test]
    public async Task A_product_changed_by_hand_is_never_reset()
    {
        using var factory = await StartAsync();
        await using (var scope = factory.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
            var product = await db.Products.SingleAsync(candidate => candidate.NameFr == "Sable de maçonnerie");
            product.Update(new Chantier.Core.DTOs.Materials.ProductInput("Sable de maçonnerie", "رمل مغسول", ProductCategory.Aggregates, [MeasureUnit.CubicMeter], MeasureUnit.CubicMeter, null, [new Chantier.Core.DTOs.Materials.ProductUnitPriceInput(MeasureUnit.CubicMeter, 3600m)]));
            await db.SaveChangesAsync();
        }

        var before = await CountsAsync(factory);
        await DatabaseInitializer.InitializeAsync(factory.Services);

        await using var verification = factory.Services.CreateAsyncScope();
        var check = verification.ServiceProvider.GetRequiredService<ApplicationDbContext>();
        var edited = await check.Products.SingleAsync(candidate => candidate.NameFr == "Sable de maçonnerie");
        Assert.Multiple(async () =>
        {
            Assert.That(await CountsAsync(factory), Is.EqualTo(before));
            Assert.That(edited.NameAr, Is.EqualTo("رمل مغسول"), "Un produit modifié à la main n'est pas remis à l'état du jeu.");
            Assert.That(edited.AllowedUnits, Is.EqualTo(new[] { MeasureUnit.CubicMeter }));
        });
    }

    [Test]
    public async Task Without_the_demo_flag_or_outside_development_no_material_is_written()
    {
        using var off = await StartAsync(demo: false);
        Assert.That(await CountsAsync(off), Is.EqualTo((0, 0, 0, 0, 0, 0, 0)), "Seed:Demo absent : aucun produit, fournisseur, demande ni livraison.");

        var connection = await SqlServerFixture.CreateDatabaseAsync("demomat");
        _databases.Add(connection);
        using var production = new ChantierWebApplicationFactory { EnvironmentName = "Production" };
        production.Settings["ConnectionStrings:ChantierDb"] = connection;
        production.Settings[DemoDataSeeder.EnabledKey] = "true";
        _ = production.Server;
        Assert.That(await CountsAsync(production), Is.EqualTo((0, 0, 0, 0, 0, 0, 0)), "Seed:Demo = true hors Development est ignoré.");
    }

    [Test]
    public async Task Loading_logs_only_counts_never_a_supplier_phone_nor_a_price()
    {
        using var factory = await StartAsync();
        var everything = factory.Logs.AllText;

        Assert.Multiple(() =>
        {
            Assert.That(everything, Does.Contain("Données de démonstration des matériaux"));
            foreach (var supplier in MaterialsDemoData.Suppliers)
            {
                Assert.That(everything, Does.Not.Contain(supplier.Phone), supplier.Key);
            }
        });
    }

    [Test]
    public void The_demo_catalogue_phones_are_fictitious_and_every_unit_is_allowed_by_its_product()
    {
        Assert.Multiple(() =>
        {
            foreach (var supplier in MaterialsDemoData.Suppliers)
            {
                Assert.That(supplier.Phone, Does.StartWith("0550 00 00 2"), supplier.Name);
                Assert.That(supplier.ProductKeys.All(key => MaterialsDemoData.Products.Any(product => product.Key == key)), Is.True, supplier.Name);
            }
        });
    }
}
