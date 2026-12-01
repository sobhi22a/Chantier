using Chantier.Core.DTOs.Materials;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Chantier.Infrastructure.SeedData.Demo;

/// <summary>
/// Catalogue de demonstration (US-MAT-016) : produits et fournisseurs, apres <see cref="DemoDataSeeder"/> : meme garde (<c>Seed:Demo = true</c> <b>et</b> Development,
/// controlee par <see cref="DatabaseInitializer"/>). Aucune demande, commande ni livraison n'est amorcee.
/// <para><b>Relancable et sans ecrasement</b> : un produit ou un fournisseur existant (meme nom normalise, corbeille comprise) est reutilise tel quel.</para>
/// </summary>
public sealed class MaterialsDemoSeeder(ApplicationDbContext db, ILogger<MaterialsDemoSeeder> logger)
{
    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        var (productsCreated, suppliersCreated) = await EnsureCatalogAsync(cancellationToken);

        logger.LogInformation(
            "Données de démonstration des matériaux : {Products} produits, {Suppliers} fournisseurs ajoutés (le reste existait déjà)",
            productsCreated, suppliersCreated);
    }

    // --- Catalogue (global) ---

    private async Task<(int ProductsCreated, int SuppliersCreated)> EnsureCatalogAsync(CancellationToken cancellationToken)
    {
        var productNames = MaterialsDemoData.Products.ToDictionary(product => product.Key, product => NameNormalizer.Normalize(product.NameFr));
        var known = await db.Products.IgnoreQueryFilters([QueryFilterNames.SoftDelete])
            .Where(product => productNames.Values.Contains(product.NormalizedNameFr))
            .ToListAsync(cancellationToken);

        var products = new Dictionary<string, Product>(StringComparer.Ordinal);
        var productsCreated = 0;
        foreach (var demo in MaterialsDemoData.Products)
        {
            var product = known.FirstOrDefault(candidate => candidate.NormalizedNameFr == productNames[demo.Key]);
            if (product is null)
            {
                product = Product.Create(new ProductInput(
                    demo.NameFr, demo.NameAr, demo.Category, demo.Units, demo.DefaultUnit, demo.BagMassKg,
                    demo.Prices.Select(price => new ProductUnitPriceInput(price.Unit, price.Price)).ToList()));
                db.Products.Add(product);
                productsCreated++;
            }

            products[demo.Key] = product;
        }

        var supplierNames = MaterialsDemoData.Suppliers.ToDictionary(supplier => supplier.Key, supplier => NameNormalizer.Normalize(supplier.Name));
        var knownSuppliers = await db.Suppliers.IgnoreQueryFilters([QueryFilterNames.SoftDelete])
            .Where(supplier => supplierNames.Values.Contains(supplier.NormalizedName))
            .ToListAsync(cancellationToken);

        var suppliersCreated = 0;
        foreach (var demo in MaterialsDemoData.Suppliers)
        {
            var supplier = knownSuppliers.FirstOrDefault(candidate => candidate.NormalizedName == supplierNames[demo.Key]);
            if (supplier is null)
            {
                var productIds = demo.ProductKeys.Select(key => products[key].Id).ToList();
                supplier = Supplier.Create(new SupplierInput(demo.Name, demo.Phone, productIds));
                db.Suppliers.Add(supplier);
                suppliersCreated++;
            }
        }

        await db.SaveChangesAsync(cancellationToken);
        return (productsCreated, suppliersCreated);
    }
}
