using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Identity;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>US-CAI-001, 007 et 008 : ouverture, fiche, « Mes caisses », vue par chef, filtres, seuil, droits et visibilite.</summary>
[TestFixture]
public class CashBoxTests : CashFixtureBase
{
    [Test]
    public async Task The_direction_opens_a_box_whose_first_funding_waits_for_the_chef()
    {
        var chef = await NewChefAsync();
        var site = await NewSiteAsync(chef);

        var response = await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id, 200_000m));
        var detail = await response.JsonAsync();
        var box = detail.GetProperty("cashBox");
        var funding = detail.Array("pendingTransfers").Single();

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), "la direction n'est affectée à aucun chantier");
            Assert.That(response.Headers.Location!.ToString(), Does.EndWith(box.Id().ToString()));
            Assert.That(response.Headers.CacheControl!.NoStore, Is.True);
            Assert.That(box.Text("number"), Is.EqualTo("CAI-001"));
            Assert.That(box.Text("siteCode"), Is.EqualTo(site.Code));
            Assert.That(box.Text("status"), Is.EqualTo("Open"));
            Assert.That(box.Text("openedOn"), Is.EqualTo(Day(Today)));
            Assert.That(box.Text("holderName"), Is.EqualTo(chef.Account.FullName));
            Assert.That(box.Text("createdByName"), Is.EqualTo(Direction.Account.FullName));
            Assert.That(box.Amount("balance"), Is.Zero);
            Assert.That(box.Amount("available"), Is.Zero);
            Assert.That(box.Amount("pendingFundingAmount"), Is.EqualTo(200_000m));
            Assert.That(box.Marks(), Is.EqualTo(new[] { "PendingConfirmation" }));
            Assert.That(funding.Text("number"), Is.EqualTo("ALM-001"));
            Assert.That(funding.Text("status"), Is.EqualTo("AwaitingConfirmation"));
            Assert.That(funding.Text("paymentMode"), Is.EqualTo("Cash"));
            Assert.That(funding.Text("date"), Is.EqualTo(Day(Today)), "date absente : aujourd'hui");
            Assert.That(detail.GetProperty("closureBlockers").Array("pendingTransfers").Single().GetString(), Is.EqualTo("ALM-001"));
        });
    }

    [Test]
    public async Task A_resend_gives_the_same_box_and_the_client_id_never_serves_another_couple()
    {
        var chef = await NewChefAsync();
        var site = await NewSiteAsync(chef);
        var other = await NewSiteAsync(chef);
        var body = OpenBody(chef.Account.Id, site.Id);

        var first = await Direction.PostAsync(Boxes, body).ExpectAsync(HttpStatusCode.Created);
        var again = await Direction.PostAsync(Boxes, body).ExpectAsync(HttpStatusCode.OK);
        var elsewhere = await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, other.Id, clientId: (Guid)body["clientId"]!))
            .RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var second = await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_DEJA_OUVERTE");
        var onOtherSite = await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, other.Id)).ExpectAsync(HttpStatusCode.Created);

        // Meme apres une cloture : le renvoi rend la caisse existante avant tout controle d'etat, puis un autre identifiant en ouvre une nouvelle.
        var boxId = first.GetProperty("cashBox").Id();
        await Factory.CloseBoxDirectlyAsync(boxId);
        var afterClosing = await Direction.PostAsync(Boxes, body).ExpectAsync(HttpStatusCode.OK);
        var reopened = await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id)).ExpectAsync(HttpStatusCode.Created);

        Assert.Multiple(() =>
        {
            Assert.That(again.GetProperty("cashBox").Id(), Is.EqualTo(boxId));
            Assert.That(afterClosing.GetProperty("cashBox").Text("status"), Is.EqualTo("Closed"));
            Assert.That(elsewhere.ErrorFields(), Is.EqualTo(new[] { "clientId" }));
            Assert.That(second.GetProperty("detail").GetString(), Is.Not.Empty);
            Assert.That(onOtherSite.GetProperty("cashBox").Text("number"), Is.EqualTo("CAI-001"), "numérotation par chantier");
            Assert.That(reopened.GetProperty("cashBox").Text("number"), Is.EqualTo("CAI-002"));
        });
    }

    [Test]
    public async Task The_opening_fields_are_checked_and_nothing_is_created()
    {
        var chef = await NewChefAsync();
        var site = await NewSiteAsync(chef);
        Dictionary<string, object?> With(string field, object? value) => OpenBody(chef.Account.Id, site.Id, overrides: body => body[field] = value);

        foreach (var (field, value) in new (string, object?)[]
                 {
                     ("amount", 0m), ("amount", -5m), ("amount", 100.005m), ("amount", 1_000_000_000_000m), ("amount", null),
                     ("holderUserId", null), ("siteId", null), ("clientId", null), ("paymentMode", null), ("lowBalanceThreshold", -1m),
                 })
        {
            var problem = await Direction.PostAsync(Boxes, With(field, value)).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
            Assert.That(problem.ErrorFields(), Does.Contain(field), $"{field} = {value}");
        }

        foreach (var date in new[] { Day(Today.AddDays(1)), "../11/2026", "2026-11-31" })
        {
            await Direction.PostAsync(Boxes, With("date", date)).RefusedAsync(HttpStatusCode.BadRequest, "DATE_INVALIDE");
        }

        Assert.That(await Factory.DbAsync(db => db.CashBoxes.CountAsync(box => box.SiteId == site.Id)), Is.Zero);
    }

    [Test]
    public async Task The_holder_must_be_an_active_chef_assigned_to_a_live_site()
    {
        var chef = await NewChefAsync();
        var site = await NewSiteAsync(chef);
        var elsewhere = await NewSiteAsync();
        var archived = await Factory.SeedSiteAsync(archived: true, members: [chef.Account.Id]);
        var foreman = await Factory.SignInAsync(RoleNames.ChefEquipe);
        await Factory.AssignDirectlyAsync(site.Id, foreman.Account.Id);
        var inactive = await NewChefAsync();
        await Factory.AssignDirectlyAsync(site.Id, inactive.Account.Id);
        await Factory.SetActiveAsync(inactive.Account.Id, false);

        var notAssigned = await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, elsewhere.Id)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CHEF_NON_AFFECTE");
        await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, archived.Id)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CHANTIER_ARCHIVE");
        await Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, Guid.NewGuid())).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        foreach (var holder in new[] { foreman.Account.Id, inactive.Account.Id, Guid.NewGuid() })
        {
            var problem = await Direction.PostAsync(Boxes, OpenBody(holder, site.Id)).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
            Assert.That(problem.ErrorFields(), Is.EqualTo(new[] { "holderUserId" }));
        }

        Assert.That(notAssigned.GetProperty("detail").GetString(), Does.Not.Contain(chef.Account.FullName));
    }

    [Test]
    public async Task Eligible_holders_are_the_couples_without_an_open_box()
    {
        var chef = await NewChefAsync();
        var first = await NewSiteAsync(chef);
        var second = await NewSiteAsync(chef);
        await Factory.SeedSiteAsync(archived: true, members: [chef.Account.Id]);
        var inactive = await NewChefAsync();
        await NewSiteAsync(inactive);
        await Factory.SetActiveAsync(inactive.Account.Id, false);

        async Task<JsonElement[]> Eligible() => (await Direction.GetAsync($"{Boxes}/eligible-holders").ExpectAsync(HttpStatusCode.OK)).Array("items");
        Guid[] SitesOf(JsonElement[] items) => items.Where(item => item.GetProperty("userId").GetGuid() == chef.Account.Id)
            .SelectMany(item => item.Array("sites")).Select(site => site.GetProperty("siteId").GetGuid()).ToArray();

        var before = await Eligible();
        await OpenBoxAsync(holder: chef, site: first);
        var after = await Eligible();

        Assert.Multiple(() =>
        {
            Assert.That(SitesOf(before), Is.EquivalentTo(new[] { first.Id, second.Id }), "ni le chantier archivé");
            Assert.That(SitesOf(after), Is.EqualTo(new[] { second.Id }));
            Assert.That(before.Select(item => item.GetProperty("userId").GetGuid()), Does.Not.Contain(inactive.Account.Id));
        });
    }

    [Test]
    public async Task Each_chef_sees_only_his_boxes_and_a_hidden_box_is_not_found()
    {
        var chef = await NewChefAsync();
        var colleague = await NewChefAsync();
        var site = await NewSiteAsync(chef, colleague);
        var otherSite = await NewSiteAsync(chef);
        var first = await OpenBoxAsync(192_499.50m, holder: chef, site: site);
        var second = await OpenBoxAsync(56_249.75m, holder: chef, site: otherSite);
        var theirs = await OpenBoxAsync(holder: colleague, site: site);

        var mine = await chef.GetAsync($"{Boxes}/mine").ExpectAsync(HttpStatusCode.OK);
        var unknown = await chef.GetAsync(BoxUrl(Guid.NewGuid())).ExpectAsync(HttpStatusCode.NotFound);
        var hidden = await chef.GetAsync(BoxUrl(theirs.Id)).ExpectAsync(HttpStatusCode.NotFound);
        await chef.GetAsync(LedgerUrl(theirs.Id)).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await chef.PostAsync(ExpensesUrl(theirs.Id), ExpenseBody(10m, Materials, Today)).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await chef.PostAsync(FundingUrl(theirs.Id, theirs.FirstFundingId, "confirm")).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        // Une alimentation d'une autre caisse n'existe pas dans la mienne.
        await chef.PostAsync(FundingUrl(first.Id, theirs.FirstFundingId, "confirm")).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");

        // Retire du chantier apres cloture : il ne voit plus ses anciennes caisses de ce chantier (H-CAI-22).
        await Factory.CloseBoxDirectlyAsync(second.Id);
        var withClosed = await chef.GetAsync($"{Boxes}/mine?includeClosed=true").ExpectAsync(HttpStatusCode.OK);
        await Admin.DeleteAsync($"{SitesTestKit.SiteBase}/{otherSite.Id}/members/{chef.Account.Id}").ContinueWith(call => Assert.That(call.Result.StatusCode, Is.EqualTo(HttpStatusCode.NoContent)));
        await chef.GetAsync(BoxUrl(second.Id)).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        var afterRemoval = await chef.GetAsync($"{Boxes}/mine?includeClosed=true").ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(mine.Array("items").Select(box => box.Id()), Is.EquivalentTo(new[] { first.Id, second.Id }));
            Assert.That(mine.Amount("totalBalance"), Is.EqualTo(248_749.25m), "CA-CAI-007.9");
            Assert.That(AuthTestHelpers.WithoutTraceId(hidden), Is.EqualTo(AuthTestHelpers.WithoutTraceId(unknown)), "indiscernable");
            Assert.That(withClosed.Array("items"), Has.Length.EqualTo(2));
            Assert.That(withClosed.Amount("totalBalance"), Is.EqualTo(192_499.50m), "total des caisses ouvertes");
            Assert.That(afterRemoval.Array("items").Select(box => box.Id()), Is.EqualTo(new[] { first.Id }));
        });
    }

    [Test]
    public async Task A_delegated_controller_sees_only_the_boxes_of_his_sites()
    {
        var name = "Contrôleur " + Guid.NewGuid().ToString("N")[..6];
        var role = await Admin.PostAsync("/api/v1/roles", new { name, permissions = new[] { Permissions.CashExpensesControl } })
            .ExpectAsync(HttpStatusCode.Created);
        var controller = await Factory.SignInAsync(name);
        var visible = await OpenBoxAsync(1_000m);
        var hidden = await OpenBoxAsync(2_000m);
        await Factory.AssignDirectlyAsync(visible.Site.Id, controller.Account.Id);

        var holders = await controller.GetAsync($"{Holders}?pageSize=200").ExpectAsync(HttpStatusCode.OK);
        var filters = await controller.GetAsync($"{Boxes}/filters").ExpectAsync(HttpStatusCode.OK);
        await controller.GetAsync(BoxUrl(visible.Id)).ExpectAsync(HttpStatusCode.OK);
        await controller.GetAsync(LedgerUrl(visible.Id)).ExpectAsync(HttpStatusCode.OK);
        await controller.GetAsync(BoxUrl(hidden.Id)).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await controller.PostAsync(FundingsUrl(visible.Id), FundingBody(10m, Today)).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await controller.PostAsync(Boxes, OpenBody(visible.Holder.Account.Id, visible.Site.Id)).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        var detail = await controller.GetAsync(BoxUrl(visible.Id)).ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(role.Array("permissions").Select(permission => permission.GetString()), Is.EquivalentTo(new[] { "CashBoxes.View", "CashExpenses.Control" }), "View ajoutée d'office");
            Assert.That(holders.GetProperty("totals").Amount("receivedAmount"), Is.EqualTo(1_000m), "ses totaux ne portent que sur ses chantiers");
            Assert.That(filters.Array("sites").Single().GetProperty("siteId").GetGuid(), Is.EqualTo(visible.Site.Id));
            Assert.That(detail.GetProperty("closureBlockers").ValueKind, Is.EqualTo(JsonValueKind.Null), "réservé à qui gère les caisses");
        });
    }

    [Test]
    public async Task Rights_are_checked_on_every_cash_route()
    {
        var box = await OpenBoxAsync();
        var conducteur = await Factory.SignInAsync(RoleNames.ConducteurTravaux);
        var achats = await Factory.SignInAsync(RoleNames.Achats);
        var equipe = await Factory.SignInAsync(RoleNames.ChefEquipe);
        await Factory.AssignDirectlyAsync(box.Site.Id, conducteur.Account.Id, achats.Account.Id, equipe.Account.Id);
        var anonymous = Factory.CreateClient();

        var reads = new[] { $"{Boxes}/mine", BoxUrl(box.Id), LedgerUrl(box.Id), Holders, $"{Boxes}/filters", $"{Boxes}/eligible-holders", Categories, Settings, $"{Check}?date={Day(Today)}" };
        foreach (var url in reads)
        {
            Assert.That((await anonymous.GetAsync(url)).StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized), url);
            foreach (var session in new[] { conducteur, achats, equipe })
            {
                Assert.That((await session.GetAsync(url)).StatusCode, Is.EqualTo(HttpStatusCode.Forbidden), $"{session.Account.Role} {url}");
            }
        }

        // Le chef n'a ni la vue d'ensemble ni la gestion ; la direction et l'administrateur n'agissent pas a la place du titulaire.
        foreach (var url in new[] { Holders, $"{Boxes}/filters", $"{Boxes}/eligible-holders" })
        {
            await box.Holder.GetAsync(url).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        }

        await box.Holder.PostAsync(FundingsUrl(box.Id), FundingBody(10m, Today)).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await box.Holder.PostAsync(Boxes, OpenBody(box.Holder.Account.Id, box.Site.Id)).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await box.Holder.PutAsync($"{BoxUrl(box.Id)}/threshold", new { version = "1" }).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        foreach (var session in new[] { Direction, Admin })
        {
            await session.PostAsync(ExpensesUrl(box.Id), ExpenseBody(10m, Materials, Today)).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
            await session.PostAsync(FundingUrl(box.Id, box.FirstFundingId, "confirm")).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        }
    }

    [Test]
    public async Task The_direction_view_adds_the_boxes_of_each_chef_and_keeps_negative_balances_visible()
    {
        // Calcul §6 : K1 192 499,50 (250 000,00 recus), K2 56 249,75, K3 5 000,00.
        var chef = await NewChefAsync();
        var other = await NewChefAsync();
        var school = await NewSiteAsync(chef, other);
        var housing = await NewSiteAsync(chef);
        var k1 = await OpenBoxAsync(250_000m, holder: chef, site: school);
        var k2 = await OpenBoxAsync(60_000m, holder: chef, site: housing);
        var k3 = await OpenBoxAsync(5_000m, holder: other, site: school);
        await SpendAsync(k1, 45_000m);
        var approved = (await Factory.DbAsync(db => db.CashExpenses.SingleAsync(expense => expense.CashBoxId == k1.Id))).Id;
        await SpendAsync(k1, 12_500.50m, category: Transport);
        var rejected = (await SpendAsync(k1, 8_000m, category: Misc, overrides: body => body["note"] = "Divers de test")).GetProperty("expense").Id();
        await Factory.SetExpenseStatusAsync(approved, Core.Entities.Cash.CashExpenseStatus.Approved);
        await Factory.SetExpenseStatusAsync(rejected, Core.Entities.Cash.CashExpenseStatus.Rejected);
        // Le statut force en base ne recalcule pas : une depense de plus declenche le recalcul complet.
        await SpendAsync(k2, 3_750.25m, category: Transport);
        var again = (await SpendAsync(k1, 1m)).GetProperty("expense").Id();
        await k1.Holder.PostAsync($"{ExpenseUrl(k1.Id, again)}/cancel", new { reasonCode = "EntryError" }).ExpectAsync(HttpStatusCode.OK);

        var overview = await Direction.GetAsync($"{Holders}?pageSize=200").ExpectAsync(HttpStatusCode.OK);
        var line = overview.Array("items").Single(item => item.GetProperty("holderUserId").GetGuid() == chef.Account.Id);
        var onSchool = await Direction.GetAsync($"{Holders}?siteId={school.Id}&sort=-balance&pageSize=1").ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(line.GetProperty("openBoxCount").GetInt32(), Is.EqualTo(2));
            Assert.That(line.Amount("receivedAmount"), Is.EqualTo(310_000m));
            Assert.That(line.Amount("spentAmount"), Is.EqualTo(61_250.75m));
            Assert.That(line.Amount("balance"), Is.EqualTo(248_749.25m));
            Assert.That(line.GetProperty("toControlCount").GetInt32(), Is.EqualTo(2));
            Assert.That(line.Amount("toControlAmount"), Is.EqualTo(16_250.75m));
            Assert.That(line.Amount("rejectedAmount"), Is.EqualTo(8_000m));
            Assert.That(line.Array("boxes").Select(box => box.Amount("balance")), Is.EquivalentTo(new[] { 192_499.50m, 56_249.75m }));
            Assert.That(onSchool.GetProperty("totalCount").GetInt32(), Is.EqualTo(2));
            Assert.That(onSchool.Array("items").Single().GetProperty("holderUserId").GetGuid(), Is.EqualTo(chef.Account.Id), "tri par solde décroissant");
            Assert.That(onSchool.GetProperty("totals").Amount("balance"), Is.EqualTo(197_499.50m), "total du chantier sur tout le filtre");
        });

        // Une caisse negative marque la ligne du chef, meme avec un total positif (CA-CAI-008.2) ; les cloturees ne comptent que sur demande.
        await SpendAsync(k3, 6_000m);
        await Factory.CloseBoxDirectlyAsync(k2.Id);
        var negative = await Direction.GetAsync($"{Holders}?siteId={school.Id}").ExpectAsync(HttpStatusCode.OK);
        var open = await Direction.GetAsync($"{Holders}?siteId={housing.Id}").ExpectAsync(HttpStatusCode.OK);
        var closed = await Direction.GetAsync($"{Holders}?siteId={housing.Id}&includeClosed=true").ExpectAsync(HttpStatusCode.OK);
        await Direction.GetAsync($"{Holders}?sort=nom").RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");

        Assert.Multiple(() =>
        {
            var third = negative.Array("items").Single(item => item.GetProperty("holderUserId").GetGuid() == other.Account.Id);
            Assert.That(third.Amount("balance"), Is.EqualTo(-1_000m));
            Assert.That(third.Marks(), Does.Contain("Negative").And.Contain("Overdraft"));
            Assert.That(open.GetProperty("totalCount").GetInt32(), Is.Zero);
            Assert.That(closed.GetProperty("totalCount").GetInt32(), Is.EqualTo(1));
        });
    }

    [Test]
    public async Task The_low_balance_threshold_is_set_with_the_current_version_and_marks_strictly_below()
    {
        var box = await OpenBoxAsync(20_000m);
        var url = $"{BoxUrl(box.Id)}/threshold";
        var version = (await ReadBoxAsync(box.Id)).Text("version");

        var set = await Direction.PutAsync(url, new { version, lowBalanceThreshold = 20_000m }).ExpectAsync(HttpStatusCode.OK);
        var stale = await Direction.PutAsync(url, new { version, lowBalanceThreshold = 1m }).RefusedAsync(HttpStatusCode.Conflict, "CONFLIT_VERSION");
        await Direction.PutAsync(url, new { version = set.Text("version"), lowBalanceThreshold = 10.005m }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await SpendAsync(box, 0.01m);
        var below = await ReadBoxAsync(box.Id);
        var removed = await Direction.PutAsync(url, new { version = below.Text("version"), lowBalanceThreshold = (decimal?)null }).ExpectAsync(HttpStatusCode.OK);
        await Factory.CloseBoxDirectlyAsync(box.Id);
        var closed = (await ReadBoxAsync(box.Id)).Text("version");
        await Direction.PutAsync(url, new { version = closed, lowBalanceThreshold = 5m }).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");

        Assert.Multiple(() =>
        {
            Assert.That(set.Marks(), Does.Not.Contain("LowBalance"), "20 000,00 n'est pas sous 20 000,00");
            Assert.That(stale.GetProperty("current").Amount("lowBalanceThreshold"), Is.EqualTo(20_000m));
            Assert.That(below.Marks(), Does.Contain("LowBalance"), "19 999,99");
            Assert.That(removed.GetProperty("lowBalanceThreshold").ValueKind, Is.EqualTo(JsonValueKind.Null));
        });
    }

    [Test]
    public async Task Categories_and_settings_describe_what_the_screens_need()
    {
        var chef = await NewChefAsync();

        var categories = (await chef.GetAsync(Categories).ExpectAsync(HttpStatusCode.OK)).Array("items");
        var settings = await chef.GetAsync(Settings).ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(categories.Select(category => category.Text("nameFr")), Is.EqualTo(new[]
            {
                "Matériaux", "Outillage et consommables", "Transport et déchargement", "Carburant", "Location et réparation", "Restauration",
                "Journalier occasionnel", "Avance ouvrier", "Paiement ouvrier ou sous-traitant", "Divers",
            }));
            Assert.That(categories.Where(category => category.GetProperty("requiresPerson").GetBoolean()).Select(category => category.Text("nameFr")), Is.EqualTo(new[] { "Avance ouvrier", "Paiement ouvrier ou sous-traitant" }));
            Assert.That(categories.Single(category => category.GetProperty("requiresNote").GetBoolean()).Text("nameFr"), Is.EqualTo("Divers"));
            Assert.That(categories.Select(category => category.Text("nameAr")), Has.All.Not.Empty);
            Assert.That(categories.Single(category => category.Text("nameFr") == "Avance ouvrier").Text("systemCode"), Is.EqualTo("WorkerAdvance"));
            Assert.That(settings.GetProperty("openingEnabled").GetBoolean(), Is.True, "développement");
            Assert.That(settings.GetProperty("oldExpenseDays").GetInt32(), Is.EqualTo(7));
            Assert.That(settings.GetProperty("largeAmountThreshold").ValueKind, Is.EqualTo(JsonValueKind.Null), "aucun montant inventé");
            Assert.That(settings.GetProperty("maxPhotosPerExpense").GetInt32(), Is.EqualTo(5));
            Assert.That(settings.GetProperty("reasons").Array("noProof"), Has.Length.EqualTo(5));
            Assert.That(settings.GetProperty("reasons").Array("fundingDispute").Select(reason => reason.GetString()), Does.Contain("WrongAmount"));
        });
    }

    [Test]
    public async Task The_roles_screen_knows_what_is_reserved_to_the_direction()
    {
        var permissions = (await Admin.GetAsync("/api/v1/roles/permissions").ExpectAsync(HttpStatusCode.OK)).Array("items");
        var escalations = new[] { Permissions.CashBoxesViewAll, Permissions.CashBoxesManage, Permissions.CashCategoriesUpdate };
        foreach (var permission in escalations)
        {
            var problem = await Admin.PostAsync("/api/v1/roles", new { name = "Escalade " + Guid.NewGuid().ToString("N")[..6], permissions = new[] { permission } })
                .RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
            Assert.That(problem.ErrorFields(), Is.EqualTo(new[] { "permissions" }), permission);
        }

        var roles = (await Admin.GetAsync("/api/v1/roles").ExpectAsync(HttpStatusCode.OK)).Array("items");
        var chefRole = roles.Single(role => role.Text("name") == RoleNames.ChefChantier);
        var chefPermissions = chefRole.Array("permissions").Select(permission => permission.GetString()!).ToList();
        await Admin.PutAsync($"/api/v1/roles/{chefRole.Id()}", new { version = chefRole.Text("version"), permissions = chefPermissions.Append(Permissions.CashBoxesManage) })
            .RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var direction = roles.Single(role => role.Text("name") == RoleNames.Direction);
        await Admin.PutAsync($"/api/v1/roles/{direction.Id()}", new { version = direction.Text("version"), permissions = direction.Array("permissions").Select(permission => permission.GetString()!) })
            .ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(permissions.Where(permission => permission.GetProperty("reservedToDirection").GetBoolean()).Select(permission => permission.Text("code")), Is.EquivalentTo(escalations));
            Assert.That(chefPermissions, Does.Contain(Permissions.CashBoxesUse).And.Contain(Permissions.CashBoxesView).And.Not.Contain(Permissions.CashExpensesControl));
        });
    }
}
