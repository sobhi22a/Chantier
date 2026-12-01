using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;

namespace Chantier.Infrastructure.SeedData.Demo;

/// <summary>
/// Catalogue de demonstration (US-MAT-016) : 13 produits et 5 fournisseurs. Aucune demande, commande ni livraison n'est amorcee.
/// Tout est <b>fictif</b> (fournisseurs, telephones, prix) : aucune donnee reelle.
/// </summary>
public static class MaterialsDemoData
{
    public sealed record DemoProduct(
        string Key,
        string NameFr,
        string? NameAr,
        ProductCategory Category,
        IReadOnlyList<MeasureUnit> Units,
        MeasureUnit DefaultUnit,
        decimal? BagMassKg,
        params ProductUnitPrice[] Prices);

    /// <param name="Phone">Numero fictif <c>0550 00 00 2x</c> : jamais un vrai numero.</param>
    public sealed record DemoSupplier(string Key, string Name, string Phone, IReadOnlyList<string> ProductKeys);

    private const string Cement = "ciment";
    private const string Monocouche = "monocouche";
    private const string Brick8 = "brique8";
    private const string Brick12 = "brique12";
    private const string Sand = "sable";
    private const string Gravel = "gravier";
    private const string Admixture = "adjuvant";
    private const string TieWire = "fil";
    private const string Steel8 = "ha8";
    private const string Steel10 = "ha10";
    private const string Steel12 = "ha12";
    private const string Steel14 = "ha14";
    private const string Steel16 = "ha16";

    public const string Sigma = "sigma";
    public const string Delta = "delta";
    public const string Epsilon = "epsilon";
    public const string Zeta = "zeta";
    public const string Eta = "eta";

    /// <summary>Catalogue de 13 produits (P-01 a P-13). Les noms arabes ne portent que le vocabulaire releve du tableau de l'US (H-MAT-24) : le reste s'affiche en francais.</summary>
    public static IReadOnlyList<DemoProduct> Products { get; } =
    [
        new(Cement, "Ciment CPJ 42,5", "إسمنت CPJ 42,5", ProductCategory.Binders, [MeasureUnit.Bag, MeasureUnit.Tonne, MeasureUnit.Kilogram], MeasureUnit.Bag, 50m, new ProductUnitPrice(MeasureUnit.Bag, 780m)),
        new(Steel8, "Rond à béton HA Ø8", "حديد التسليح HA Ø8", ProductCategory.Steel, [MeasureUnit.Tonne, MeasureUnit.Kilogram], MeasureUnit.Tonne, null, new ProductUnitPrice(MeasureUnit.Tonne, 98000m)),
        new(Steel10, "Rond à béton HA Ø10", "حديد التسليح HA Ø10", ProductCategory.Steel, [MeasureUnit.Tonne, MeasureUnit.Kilogram], MeasureUnit.Tonne, null, new ProductUnitPrice(MeasureUnit.Tonne, 96000m)),
        new(Steel12, "Rond à béton HA Ø12", "حديد التسليح HA Ø12", ProductCategory.Steel, [MeasureUnit.Tonne, MeasureUnit.Kilogram], MeasureUnit.Tonne, null, new ProductUnitPrice(MeasureUnit.Tonne, 95000m)),
        new(Steel14, "Rond à béton HA Ø14", "حديد التسليح HA Ø14", ProductCategory.Steel, [MeasureUnit.Tonne, MeasureUnit.Kilogram], MeasureUnit.Tonne, null, new ProductUnitPrice(MeasureUnit.Tonne, 95000m)),
        new(Steel16, "Rond à béton HA Ø16", "حديد التسليح HA Ø16", ProductCategory.Steel, [MeasureUnit.Tonne, MeasureUnit.Kilogram], MeasureUnit.Tonne, null, new ProductUnitPrice(MeasureUnit.Tonne, 94000m)),
        new(Brick8, "Brique creuse 8 trous", "آجر مجوف 8 ثقوب", ProductCategory.Masonry, [MeasureUnit.Piece], MeasureUnit.Piece, null, new ProductUnitPrice(MeasureUnit.Piece, 28m)),
        new(Brick12, "Brique creuse 12 trous", "آجر مجوف 12 ثقبًا", ProductCategory.Masonry, [MeasureUnit.Piece], MeasureUnit.Piece, null, new ProductUnitPrice(MeasureUnit.Piece, 35m)),
        new(Sand, "Sable de maçonnerie", "رمل", ProductCategory.Aggregates, [MeasureUnit.CubicMeter, MeasureUnit.Tonne], MeasureUnit.CubicMeter, null, new ProductUnitPrice(MeasureUnit.CubicMeter, 3500m), new ProductUnitPrice(MeasureUnit.Tonne, 2300m)),
        new(Gravel, "Gravier 8/15", "حصى 8/15", ProductCategory.Aggregates, [MeasureUnit.CubicMeter, MeasureUnit.Tonne], MeasureUnit.CubicMeter, null, new ProductUnitPrice(MeasureUnit.CubicMeter, 3800m), new ProductUnitPrice(MeasureUnit.Tonne, 2500m)),
        new(Admixture, "Adjuvant plastifiant", "مادة مضافة", ProductCategory.Admixtures, [MeasureUnit.Liter], MeasureUnit.Liter, null, new ProductUnitPrice(MeasureUnit.Liter, 420m)),
        new(Monocouche, "Mortier monocouche", null, ProductCategory.FinishingWorks, [MeasureUnit.Bag, MeasureUnit.Tonne, MeasureUnit.Kilogram], MeasureUnit.Bag, 25m, new ProductUnitPrice(MeasureUnit.Bag, 650m)),
        new(TieWire, "Fil d'attache", null, ProductCategory.Steel, [MeasureUnit.Kilogram], MeasureUnit.Kilogram, null, new ProductUnitPrice(MeasureUnit.Kilogram, 240m)),
    ];

    /// <summary>Les 5 fournisseurs fictifs (F-01 a F-05), telephones fictifs <c>0550 00 00 21</c> a <c>25</c>.</summary>
    public static IReadOnlyList<DemoSupplier> Suppliers { get; } =
    [
        new(Sigma, "Cimenterie Sigma (fictive)", "0550 00 00 21", [Cement, Monocouche]),
        new(Delta, "Aciers Delta (fictifs)", "0550 00 00 22", [Steel8, Steel10, Steel12, Steel14, Steel16, TieWire]),
        new(Epsilon, "Briqueterie Epsilon (fictive)", "0550 00 00 23", [Brick8, Brick12]),
        new(Zeta, "Sablière Zêta (fictive)", "0550 00 00 24", [Sand, Gravel]),
        new(Eta, "Adjuvants Êta (fictifs)", "0550 00 00 25", [Admixture]),
    ];

}
