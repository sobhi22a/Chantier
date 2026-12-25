using System.Net;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>Gestion des catégories de dépense : ajouter, modifier, désactiver (jamais supprimer), depuis « Nouvelle dépense ».</summary>
[TestFixture]
public class CashCategoryTests : CashFixtureBase
{
    private static object Body(string name, string? nameAr = null, bool requiresPerson = false, bool requiresNote = false, string? version = null)
        => new { version, nameFr = name, nameAr, requiresPerson, requiresNote };

    [Test]
    public async Task The_chef_adds_a_category_that_every_chef_then_sees_after_the_others()
    {
        var chef = await NewChefAsync();
        var other = await NewChefAsync();
        var name = "Gasoil " + Guid.NewGuid().ToString("N")[..6];

        var created = await chef.PostAsync(Categories, Body(name, "مازوت", requiresNote: true)).ExpectAsync(HttpStatusCode.Created);
        var listed = (await other.GetAsync(Categories).ExpectAsync(HttpStatusCode.OK)).Array("items");

        Assert.Multiple(() =>
        {
            Assert.That(created.Text("nameFr"), Is.EqualTo(name));
            Assert.That(created.Text("nameAr"), Is.EqualTo("مازوت"));
            Assert.That(created.GetProperty("requiresNote").GetBoolean(), Is.True);
            Assert.That(created.GetProperty("requiresPerson").GetBoolean(), Is.False);
            Assert.That(created.GetProperty("isActive").GetBoolean(), Is.True);
            Assert.That(created.GetProperty("systemCode").ValueKind, Is.EqualTo(System.Text.Json.JsonValueKind.Null));
            Assert.That(listed.Last().Text("nameFr"), Is.EqualTo(name), "à la suite des autres");
        });
    }

    [Test]
    public async Task A_name_already_taken_is_refused_whatever_the_case_or_the_accents()
    {
        var chef = await NewChefAsync();

        await chef.PostAsync(Categories, Body("MATÉRIAUX")).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CATEGORIE_EXISTANTE");
        await chef.PostAsync(Categories, Body("   ")).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await chef.PostAsync(Categories, Body(new string('x', 101))).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
    }

    [Test]
    public async Task A_category_is_renamed_with_its_version_and_a_stale_version_conflicts()
    {
        var chef = await NewChefAsync();
        var created = await chef.PostAsync(Categories, Body("Ciment " + Guid.NewGuid().ToString("N")[..6])).ExpectAsync(HttpStatusCode.Created);
        var url = $"{Categories}/{created.Id()}";
        var renamed = "Ciment gris " + Guid.NewGuid().ToString("N")[..6];

        var updated = await chef.PutAsync(url, Body(renamed, requiresPerson: true, version: created.Text("version"))).ExpectAsync(HttpStatusCode.OK);
        var stale = await chef.PutAsync(url, Body("Autre nom", version: created.Text("version"))).RefusedAsync(HttpStatusCode.Conflict, "CONFLIT_VERSION");
        await chef.PutAsync(url, Body("Matériaux", version: updated.Text("version"))).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CATEGORIE_EXISTANTE");
        await chef.PutAsync($"{Categories}/{Guid.NewGuid()}", Body("Inconnue", version: "1")).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");

        Assert.Multiple(() =>
        {
            Assert.That(updated.Text("nameFr"), Is.EqualTo(renamed));
            Assert.That(updated.GetProperty("requiresPerson").GetBoolean(), Is.True);
            Assert.That(updated.Text("version"), Is.Not.EqualTo(created.Text("version")));
            Assert.That(stale.GetProperty("current").Text("nameFr"), Is.EqualTo(renamed));
        });
    }

    [Test]
    public async Task Deactivating_hides_a_category_without_touching_its_expenses_and_it_can_come_back()
    {
        var box = await OpenBoxAsync();
        var created = await box.Holder.PostAsync(Categories, Body("Peinture " + Guid.NewGuid().ToString("N")[..6])).ExpectAsync(HttpStatusCode.Created);
        var id = created.Id();
        await SpendAsync(box, 1_000m, category: id);

        var off = await box.Holder.PostAsync($"{Categories}/{id}/deactivate").ExpectAsync(HttpStatusCode.OK);
        var offAgain = await box.Holder.PostAsync($"{Categories}/{id}/deactivate").ExpectAsync(HttpStatusCode.OK);
        var active = (await box.Holder.GetAsync(Categories).ExpectAsync(HttpStatusCode.OK)).Array("items");
        var all = (await box.Holder.GetAsync($"{Categories}?includeInactive=true").ExpectAsync(HttpStatusCode.OK)).Array("items");
        var on = await box.Holder.PostAsync($"{Categories}/{id}/activate").ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(off.GetProperty("isActive").GetBoolean(), Is.False);
            Assert.That(offAgain.Text("version"), Is.EqualTo(off.Text("version")), "idempotent");
            Assert.That(active.Select(category => category.Id()), Does.Not.Contain(id));
            Assert.That(all.Select(category => category.Id()), Does.Contain(id), "la dépense déjà saisie garde sa catégorie");
            Assert.That(on.GetProperty("isActive").GetBoolean(), Is.True);
        });
    }

    [Test]
    public async Task The_system_category_cannot_be_deactivated_nor_freed_from_the_person()
    {
        var chef = await NewChefAsync();
        var advance = (await chef.GetAsync(Categories).ExpectAsync(HttpStatusCode.OK)).Array("items").Single(category => category.Text("systemCode") == "WorkerAdvance");
        var url = $"{Categories}/{advance.Id()}";

        await chef.PostAsync($"{url}/deactivate").RefusedAsync(HttpStatusCode.UnprocessableEntity, "CATEGORIE_SYSTEME");
        await chef.PutAsync(url, Body("Avance ouvrier", requiresPerson: false, version: advance.Text("version"))).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CATEGORIE_SYSTEME");
        var renamed = await chef.PutAsync(url, Body("Avance ouvrier", "سلفة", requiresPerson: true, version: advance.Text("version"))).ExpectAsync(HttpStatusCode.OK);

        Assert.That(renamed.Text("systemCode"), Is.EqualTo("WorkerAdvance"), "le code système ne change jamais");
    }

    [Test]
    public async Task Only_the_roles_holding_the_right_manage_categories()
    {
        var created = await Direction.PostAsync(Categories, Body("Direction " + Guid.NewGuid().ToString("N")[..6])).ExpectAsync(HttpStatusCode.Created);
        foreach (var role in new[] { RoleNames.ConducteurTravaux, RoleNames.Achats, RoleNames.ChefEquipe })
        {
            var session = await Factory.SignInAsync(role);
            await session.PostAsync(Categories, Body("Interdit")).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
            await session.PutAsync($"{Categories}/{created.Id()}", Body("Interdit", version: created.Text("version"))).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
            await session.PostAsync($"{Categories}/{created.Id()}/deactivate").RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        }
    }
}
