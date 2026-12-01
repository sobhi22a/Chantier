using System.Net;
using System.Text.Json;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.DeliveriesTestKit;
using static Chantier.IntegrationTests.Support.MaterialsTestKit;
using static Chantier.IntegrationTests.Support.RequestsTestKit;

namespace Chantier.IntegrationTests.Materials;

/// <summary>Socle des tests de commandes, livraisons, photos et suivi : un fournisseur, un sable (m3, t) et les enchainements demande validee puis commandee.</summary>
public abstract class DeliveryFixtureBase : MaterialsFixtureBase
{
    protected Guid SupplierId { get; private set; }

    protected Guid SandId { get; private set; }

    [OneTimeSetUp]
    public async Task CreateSupplierAndSand()
    {
        SupplierId = (await Admin.CreateSupplierAsync()).Id();
        SandId = (await Admin.CreateProductAsync(ProductBody(UniqueName("Sable"), ["m3", "t"], "m3", null, "Aggregates"))).Id();
    }

    /// <summary>Demande creee par le chef de chantier puis validee par le conducteur.</summary>
    protected async Task<Guid> ValidatedAsync(decimal value = 600m, string unit = "sac", Guid? siteId = null, Guid? productId = null)
    {
        var site = siteId ?? Site.Id;
        var id = await Chef.NewRequestIdAsync(site, productId ?? CementId, value, unit);
        var approved = await Conducteur.PostAsync($"{RequestUrl(site, id)}/approve");
        Assert.That(approved.StatusCode, Is.EqualTo(HttpStatusCode.OK), await approved.Content.ReadAsStringAsync());
        return id;
    }

    /// <summary>Prix des produits de test (unite par defaut).</summary>
    protected const decimal UsualPrice = 780m;

    /// <summary>Demande validee puis commandee par les Achats (statut <c>Ordered</c>), au prix de la fiche ; <paramref name="price"/> le change le temps de la commande.</summary>
    protected async Task<Guid> OrderedRequestAsync(decimal value = 600m, string unit = "sac", decimal price = UsualPrice, Guid? productId = null, Guid? siteId = null, DateOnly? expected = null)
    {
        var site = siteId ?? Site.Id;
        var id = await ValidatedAsync(value, unit, site, productId);
        if (price != UsualPrice)
        {
            await Factory.SetProductPriceAsync(productId ?? CementId, price);
        }

        var response = await Achats.PostAsync(OrderUrl(site, id), OrderBody(SupplierId, orderDate: expected is { } planned && planned < Factory.Today() ? planned : null, expected: expected));
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
        if (price != UsualPrice)
        {
            await Factory.SetProductPriceAsync(productId ?? CementId, UsualPrice);
        }

        return id;
    }

    /// <summary>Produit au kilogramme (convertible en tonne), au prix demande.</summary>
    protected async Task<Guid> KilogramProductAsync(decimal price)
    {
        var id = (await Admin.CreateProductAsync(ProductBody(UniqueName("Fil"), ["kg", "t"], "kg", null, "Steel"))).Id();
        await Factory.SetProductPriceAsync(id, price);
        return id;
    }

    protected async Task<JsonElement> ReadRequestAsync(Guid requestId, ApiSession? session = null, Guid? siteId = null)
        => await (await (session ?? Conducteur).GetAsync(RequestUrl(siteId ?? Site.Id, requestId))).JsonAsync();

    /// <summary>
    /// Livraison enregistree par le chef de chantier (le fournisseur de la commande est repris si rien n'est precise) ; <paramref name="by"/> change l'auteur.
    /// </summary>
    protected async Task<JsonElement> DeliverAsync(Guid? requestId, decimal value, string unit, Guid? siteId = null, Guid? productId = null, string? note = null, DateOnly? date = null, Action<Dictionary<string, object?>>? overrides = null, ApiSession? by = null)
        => await (by ?? Chef).CreateDeliveryAsync(
            siteId ?? Site.Id,
            DeliveryBody(requestId, value, unit, date ?? Factory.Today(), SupplierId, productId, note, overrides: overrides));
}
