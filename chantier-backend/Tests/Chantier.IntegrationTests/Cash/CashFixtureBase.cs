using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>Caisse ouverte pour un test : son chantier, son titulaire et sa premiere alimentation.</summary>
public sealed record OpenedBox(Guid Id, SeededSite Site, ApiSession Holder, Guid FirstFundingId);

/// <summary>
/// Socle des tests de la caisse : une base propre a la classe, la direction et l'administrateur <b>affectes a aucun chantier</b>. Chaque test ouvre ses
/// caisses sur des chantiers et pour des chefs neufs : aucun test ne depend d'un autre.
/// </summary>
public abstract class CashFixtureBase
{
    private string _database = string.Empty;
    private Dictionary<string, Guid> _categories = [];

    protected ChantierWebApplicationFactory Factory { get; private set; } = null!;

    protected ApiSession Admin { get; private set; } = null!;

    protected ApiSession Direction { get; private set; } = null!;

    protected DateOnly Today => Factory.Today();

    protected Guid Materials => _categories["Matériaux"];

    protected Guid Transport => _categories["Transport et déchargement"];

    protected Guid Casual => _categories["Journalier occasionnel"];

    protected Guid Advance => _categories["Avance ouvrier"];

    protected Guid Misc => _categories["Divers"];

    [OneTimeSetUp]
    public async Task CreateCashFixture()
    {
        _database = await SqlServerFixture.CreateDatabaseAsync("cash");
        Factory = new ChantierWebApplicationFactory();
        Factory.Settings["ConnectionStrings:ChantierDb"] = _database;
        Admin = await Factory.SignInAsync(RoleNames.Admin);
        Direction = await Factory.SignInAsync(RoleNames.Direction);
        _categories = await Factory.DbAsync(db => db.CashCategories.AsNoTracking().ToDictionaryAsync(category => category.NameFr, category => category.Id));
    }

    [OneTimeTearDown]
    public async Task DisposeCashFixture()
    {
        Factory.Dispose();
        await SqlServerFixture.DropDatabaseAsync(_database);
    }

    protected Task<ApiSession> NewChefAsync() => Factory.SignInAsync(RoleNames.ChefChantier);

    protected Task<SeededSite> NewSiteAsync(params ApiSession[] members)
        => Factory.SeedSiteAsync(members: members.Select(member => member.Account.Id).ToArray());

    /// <summary>La direction ouvre une caisse ; <paramref name="confirm"/> : le chef confirme aussitot la premiere remise.</summary>
    protected async Task<OpenedBox> OpenBoxAsync(decimal amount = 200_000m, bool confirm = true, ApiSession? holder = null, SeededSite? site = null)
    {
        holder ??= await NewChefAsync();
        site ??= await NewSiteAsync(holder);
        var detail = await Direction.PostAsync(Boxes, OpenBody(holder.Account.Id, site.Id, amount)).ExpectAsync(HttpStatusCode.Created);
        var boxId = detail.GetProperty("cashBox").Id();
        var fundingId = detail.Array("pendingTransfers")[0].Id();
        if (confirm)
        {
            await holder.PostAsync(FundingUrl(boxId, fundingId, "confirm")).ExpectAsync(HttpStatusCode.OK);
        }

        return new OpenedBox(boxId, site, holder, fundingId);
    }

    /// <summary>Depense saisie par le titulaire ; renvoie <c>{ expense, cashBoxes }</c>.</summary>
    protected Task<JsonElement> SpendAsync(OpenedBox box, decimal amount, Action<Dictionary<string, object?>>? overrides = null, Guid? category = null, DateOnly? date = null)
        => box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(amount, category ?? Materials, date ?? Today, overrides: overrides))
            .ExpectAsync(HttpStatusCode.Created);

    protected async Task<JsonElement> ReadBoxAsync(Guid boxId, ApiSession? session = null)
        => (await (session ?? Direction).GetAsync(BoxUrl(boxId)).ExpectAsync(HttpStatusCode.OK)).GetProperty("cashBox");

    protected async Task<JsonElement> ReadExpenseAsync(OpenedBox box, Guid expenseId)
        => await box.Holder.GetAsync(ExpenseUrl(box.Id, expenseId)).ExpectAsync(HttpStatusCode.OK);

    /// <summary>Personne creee puis affectee au chantier par le chef (droits existants).</summary>
    protected async Task<Guid> NewPersonAsync(ApiSession chef, Guid siteId, string name = "Rachid Fictif", bool assign = true)
    {
        var trades = await chef.GetAsync("/api/v1/trades").ExpectAsync(HttpStatusCode.OK);
        var trade = trades.Array("items")[0].Id();
        var tier = (await chef.PostAsync("/api/v1/tiers", new { fullName = name, tradeIds = new[] { trade } }).ExpectAsync(HttpStatusCode.Created)).Id();
        if (assign)
        {
            await chef.PutAsync($"/api/v1/sites/{siteId}/tiers/{tier}").ExpectAsync(HttpStatusCode.Created);
        }

        return tier;
    }
}
