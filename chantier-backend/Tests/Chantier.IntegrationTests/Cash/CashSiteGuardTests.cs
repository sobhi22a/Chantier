using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>A-9 (CA-CAI-013.5) et ADR 0026 : une caisse ouverte retient son titulaire ; l'affectation ne « touche » que les lignes de caisse du titulaire.</summary>
[TestFixture]
public class CashSiteGuardTests : CashFixtureBase
{
    [Test]
    public async Task An_open_box_blocks_removal_role_change_and_archiving_but_not_deactivation()
    {
        var holder = await NewChefAsync();
        var colleague = await NewChefAsync();
        var site = await NewSiteAsync(holder, colleague);
        var box = await OpenBoxAsync(holder: holder, site: site);
        var members = $"{SiteBase}/{site.Id}/members";
        var user = await Admin.GetAsync($"/api/v1/users/{holder.Account.Id}").ExpectAsync(HttpStatusCode.OK);
        object Change(string role, string version) => new { version, fullName = holder.Account.FullName, roleName = role, language = "fr" };

        var removal = await Admin.DeleteAsync($"{members}/{holder.Account.Id}").RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_OUVERTE_SUR_CHANTIER");
        var role = await Admin.PutAsync($"/api/v1/users/{holder.Account.Id}", Change(RoleNames.ChefEquipe, user.Text("version")))
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_OUVERTE_SUR_CHANTIER");
        var archive = await Admin.PostAsync($"{SiteBase}/{site.Id}/archive").RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_OUVERTE_SUR_CHANTIER");
        // Sans changer de role, le compte se modifie ; le collegue se retire.
        var renamed = await Admin.PutAsync($"/api/v1/users/{holder.Account.Id}", Change(RoleNames.ChefChantier, user.Text("version"))).ExpectAsync(HttpStatusCode.OK);
        Assert.That((await Admin.DeleteAsync($"{members}/{colleague.Account.Id}")).StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        await Admin.PostAsync($"/api/v1/users/{holder.Account.Id}/deactivate").ExpectAsync(HttpStatusCode.OK);
        var disabled = await ReadBoxAsync(box.Id);
        var site1 = await Admin.GetAsync($"{SiteBase}/{site.Id}").ExpectAsync(HttpStatusCode.OK);

        // Caisse cloturee : tout redevient possible.
        await Factory.CloseBoxDirectlyAsync(box.Id);
        await Admin.PutAsync($"/api/v1/users/{holder.Account.Id}", Change(RoleNames.ChefEquipe, (await Admin.GetAsync($"/api/v1/users/{holder.Account.Id}").ExpectAsync(HttpStatusCode.OK)).Text("version")))
            .ExpectAsync(HttpStatusCode.OK);
        Assert.That((await Admin.DeleteAsync($"{members}/{holder.Account.Id}")).StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        await Admin.PostAsync($"{SiteBase}/{site.Id}/archive").ExpectAsync(HttpStatusCode.OK);

        var label = $"{site.Code} / CAI-001";
        Assert.Multiple(() =>
        {
            foreach (var problem in new[] { removal, role, archive })
            {
                Assert.That(problem.GetProperty("errors").Array("cashBoxes").Select(item => item.GetString()), Is.EqualTo(new[] { label }));
            }

            Assert.That(renamed.Text("role"), Is.EqualTo(RoleNames.ChefChantier));
            Assert.That(disabled.Marks(), Does.Contain("HolderDisabled"));
            Assert.That(disabled.Text("status"), Is.EqualTo("Open"));
            Assert.That(site1.GetProperty("archivedAt").ValueKind, Is.EqualTo(JsonValueKind.Null));
        });
    }

    [Test]
    public async Task Archiving_lists_every_open_box_of_the_site()
    {
        var first = await NewChefAsync();
        var second = await NewChefAsync();
        var site = await NewSiteAsync(first, second);
        await OpenBoxAsync(holder: first, site: site);
        await OpenBoxAsync(holder: second, site: site);

        var problem = await Admin.PostAsync($"{SiteBase}/{site.Id}/archive").RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_OUVERTE_SUR_CHANTIER");

        Assert.That(
            problem.GetProperty("errors").Array("cashBoxes").Select(item => item.GetString()),
            Is.EqualTo(new[] { $"{site.Code} / CAI-001", $"{site.Code} / CAI-002" }));
    }

    [Test]
    public async Task Assigning_someone_touches_only_the_cash_lines_of_that_holder()
    {
        var returning = await NewChefAsync();
        var other = await NewChefAsync();
        var site = await NewSiteAsync(returning, other);
        var his = await OpenBoxAsync(holder: returning, site: site);
        var theirs = await OpenBoxAsync(holder: other, site: site);
        await SpendWithPhotoAsync(his);
        await SpendWithPhotoAsync(theirs);
        await Factory.CloseBoxDirectlyAsync(his.Id);
        Assert.That((await Admin.DeleteAsync($"{SiteBase}/{site.Id}/members/{returning.Account.Id}")).StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        var before = await VersionsAsync(site.Id);

        await Admin.PutAsync($"{SiteBase}/{site.Id}/members/{returning.Account.Id}").ExpectAsync(HttpStatusCode.Created);

        var after = await VersionsAsync(site.Id);
        Assert.Multiple(() =>
        {
            foreach (var (key, version) in before)
            {
                if (key.Box == his.Id)
                {
                    Assert.That(after[key], Is.GreaterThan(version), $"{key.Kind} du titulaire réaffecté : renvoyé à son téléphone");
                }
                else
                {
                    Assert.That(after[key], Is.EqualTo(version), $"{key.Kind} d'un collègue : jamais réécrit");
                }
            }

            Assert.That(before.Keys.Select(key => key.Kind).Distinct(), Is.EquivalentTo(new[] { "box", "transfer", "expense", "photo" }));
        });
    }

    private async Task SpendWithPhotoAsync(OpenedBox box)
    {
        var expense = (await SpendAsync(box, 10m)).GetProperty("expense").Id();
        var jpeg = DeliveriesTestKit.Jpeg(71);
        await box.Holder.PostAsync(ExpensePhotosUrl(box.Id, expense), new
        {
            clientId = Guid.NewGuid(),
            takenAt = "2026-11-26T08:10:00Z",
            contentType = "image/jpeg",
            sizeBytes = jpeg.Length,
            sha256 = DeliveriesTestKit.Sha256Hex(jpeg),
        }).ExpectAsync(HttpStatusCode.Created);
    }

    private Task<Dictionary<(string Kind, Guid Box, Guid Id), ulong>> VersionsAsync(Guid siteId) => Factory.DbAsync(async db =>
    {
        var result = new Dictionary<(string, Guid, Guid), ulong>();
        foreach (var box in await db.CashBoxes.AsNoTracking().Where(row => row.SiteId == siteId).ToListAsync())
        {
            result[("box", box.Id, box.Id)] = box.RowVersion;
        }

        foreach (var transfer in await db.CashTransfers.AsNoTracking().Where(row => row.SiteId == siteId).ToListAsync())
        {
            result[("transfer", transfer.CashBoxId, transfer.Id)] = transfer.RowVersion;
        }

        var expenses = await db.CashExpenses.AsNoTracking().Where(row => row.SiteId == siteId).ToListAsync();
        foreach (var expense in expenses)
        {
            result[("expense", expense.CashBoxId, expense.Id)] = expense.RowVersion;
        }

        foreach (var photo in await db.Photos.AsNoTracking().Where(row => row.SiteId == siteId && row.CashExpenseId != null).ToListAsync())
        {
            result[("photo", expenses.Single(expense => expense.Id == photo.CashExpenseId).CashBoxId, photo.Id)] = photo.RowVersion;
        }

        return result;
    });
}
