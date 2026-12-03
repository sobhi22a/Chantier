using System.Net;
using Chantier.Core.Entities.Cash;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;
using static Chantier.IntegrationTests.Support.DeliveriesTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>US-CAI-005 (avances par personne et par mois) et US-CAI-006 (« Mettre sur une autre caisse », rien n'est perdu).</summary>
[TestFixture]
public class CashAdvanceAndMoveTests : CashFixtureBase
{
    private const string Advances = "/api/v1/cash-advances";
    private const string PayrollAdvances = "/api/v1/payroll/cash-advances";

    private string Month => Today.ToString("yyyy-MM");

    [Test]
    public async Task Advances_are_summed_per_person_and_month_with_rejected_ones_apart_and_cancelled_ones_ignored()
    {
        var chef = await NewChefAsync();
        var site = await NewSiteAsync(chef);
        var box = await OpenBoxAsync(holder: chef, site: site);
        var person = await NewPersonAsync(chef, site.Id, "Rachid Fictif");

        await SpendAsync(box, 5_000m, body => body["tierId"] = person, Advance);
        var rejected = await SpendAsync(box, 4_500m, body => body["tierId"] = person, Advance);
        var cancelled = await SpendAsync(box, 700m, body => body["tierId"] = person, Advance);
        await SpendAsync(box, 2_000m, date: Today.AddMonths(-1).AddDays(-1));
        await Direction.PostAsync(
            $"{ExpenseUrl(box.Id, rejected.GetProperty("expense").Id())}/reject",
            new { version = rejected.GetProperty("expense").Text("version"), reasonCode = "Unjustified" }).ExpectAsync(HttpStatusCode.OK);
        await chef.PostAsync(
            $"{ExpenseUrl(box.Id, cancelled.GetProperty("expense").Id())}/cancel", new { reasonCode = "EntryError" }).ExpectAsync(HttpStatusCode.OK);

        var forDirection = await Direction.GetAsync($"{Advances}?month={Month}&tierId={person}").ExpectAsync(HttpStatusCode.OK);
        var forPayroll = await Admin.GetAsync($"{PayrollAdvances}?month={Month}&q=rachid").ExpectAsync(HttpStatusCode.OK);
        var forChef = await chef.GetAsync($"{Advances}?month={Month}").ExpectAsync(HttpStatusCode.OK);
        var forColleague = await (await NewChefAsync()).GetAsync($"{Advances}?month={Month}").ExpectAsync(HttpStatusCode.OK);
        var lastMonth = await Direction.GetAsync($"{Advances}?month={Today.AddMonths(-1):yyyy-MM}&tierId={person}").ExpectAsync(HttpStatusCode.OK);
        var payrollMonth = await Admin.GetAsync($"/api/v1/payroll?month={Month}").ExpectAsync(HttpStatusCode.OK);
        var payrollLastMonth = await Admin.GetAsync($"/api/v1/payroll?month={Today.AddMonths(-1):yyyy-MM}").ExpectAsync(HttpStatusCode.OK);

        await Direction.GetAsync(Advances).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await Direction.GetAsync($"{Advances}?month=2026-13").RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await Direction.GetAsync($"{PayrollAdvances}?month={Month}").RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");

        Assert.Multiple(() =>
        {
            Assert.That(forDirection.Amount("total"), Is.EqualTo(5_000m));
            Assert.That(forDirection.Amount("rejectedTotal"), Is.EqualTo(4_500m));
            var item = forDirection.Array("items").Single();
            Assert.That(item.Text("fullName"), Is.EqualTo("Rachid Fictif"));
            Assert.That(item.Array("sites").Single().Text("siteCode"), Is.EqualTo(site.Code));
            Assert.That(forPayroll.Array("items").Select(person => person.Text("fullName")), Does.Contain("Rachid Fictif"));
            Assert.That(forChef.Array("items").Single().Amount("total"), Is.EqualTo(5_000m));
            Assert.That(forColleague.Array("items"), Is.Empty, "un titulaire ne voit que ses caisses");
            Assert.That(lastMonth.Array("items"), Is.Empty, "le mois est celui de la date de la dépense");

            // La liste de paie du mois montre l'avance (sans la rejetée ni l'annulée), en lecture seule.
            var payrollRow = payrollMonth.Array("rows").Single(row => row.Text("fullName") == "Rachid Fictif");
            Assert.That(payrollRow.Amount("cashAdvanceAmount"), Is.EqualTo(5_000m));
            Assert.That(
                payrollLastMonth.Array("rows").Where(row => row.Text("fullName") == "Rachid Fictif").Select(row => row.Amount("cashAdvanceAmount")),
                Is.All.Zero);
        });
    }

    [Test]
    public async Task A_wrong_box_expense_moves_to_the_other_box_with_its_photo_and_nothing_is_lost()
    {
        var chef = await NewChefAsync();
        var siteA = await NewSiteAsync(chef);
        var siteB = await NewSiteAsync(chef);
        var from = await OpenBoxAsync(100_000m, holder: chef, site: siteA);
        var to = await OpenBoxAsync(50_000m, holder: chef, site: siteB);
        var spent = await SpendAsync(from, 10_000m, body =>
        {
            body["noProofReasonCode"] = null;
            body["withPhoto"] = true;
        });
        var expenseId = spent.GetProperty("expense").Id();
        var jpeg = new byte[] { 0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4 };
        await chef.PostAsync(
            ExpensePhotosUrl(from.Id, expenseId),
            new { clientId = Guid.NewGuid(), takenAt = "2026-11-26T08:10:00Z", contentType = "image/jpeg", sizeBytes = jpeg.Length, sha256 = Sha256Hex(jpeg) })
            .ExpectAsync(HttpStatusCode.Created);
        var move = $"{ExpenseUrl(from.Id, expenseId)}/move";
        var newClientId = Guid.NewGuid();

        var moved = await chef.PostAsync(move, new { targetCashBoxId = to.Id, newClientId }).ExpectAsync(HttpStatusCode.Created);
        var resent = await chef.PostAsync(move, new { targetCashBoxId = to.Id, newClientId }).ExpectAsync(HttpStatusCode.OK);
        var original = await ReadExpenseAsync(from, expenseId);
        var newId = moved.GetProperty("expense").Id();
        var photo = await Factory.DbAsync(db => db.Photos.AsNoTracking().SingleAsync(row => row.CashExpenseId == newId));
        var oldPhotos = await Factory.DbAsync(db => db.Photos.AsNoTracking().CountAsync(row => row.CashExpenseId == expenseId));

        await chef.PostAsync(move, new { targetCashBoxId = to.Id, newClientId = Guid.NewGuid() }).RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");
        await chef.PostAsync(move, new { targetCashBoxId = from.Id, newClientId = Guid.NewGuid() }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await Direction.PostAsync(move, new { targetCashBoxId = to.Id, newClientId = Guid.NewGuid() }).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        var colleagueBox = await OpenBoxAsync();
        await chef.PostAsync(move, new { targetCashBoxId = colleagueBox.Id, newClientId = Guid.NewGuid() }).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");

        Assert.Multiple(() =>
        {
            Assert.That(moved.GetProperty("expense").Text("cashBoxId"), Is.EqualTo(to.Id.ToString()));
            Assert.That(moved.GetProperty("expense").Text("status"), Is.EqualTo("Submitted"));
            Assert.That(moved.GetProperty("expense").Amount("amount"), Is.EqualTo(10_000m));
            Assert.That(moved.GetProperty("expense").Text("number"), Is.EqualTo("DEC-001"), "nouveau numéro du chantier de la caisse cible");
            Assert.That(moved.GetProperty("expense").GetProperty("movedFrom").Text("siteCode"), Is.EqualTo(siteA.Code));
            Assert.That(moved.GetProperty("expense").GetProperty("pendingPhotoCount").GetInt32(), Is.EqualTo(1), "le justificatif suit la dépense");
            Assert.That(moved.GetProperty("cashBoxes").EnumerateArray().Select(box => box.Amount("balance")), Is.EqualTo(new[] { 100_000m, 40_000m }));
            Assert.That(resent.GetProperty("expense").Id(), Is.EqualTo(newId), "même newClientId : même dépense");
            Assert.That(original.Text("status"), Is.EqualTo("Cancelled"));
            Assert.That(original.GetProperty("cancellation").Text("reasonCode"), Is.EqualTo("WrongBox"));
            Assert.That(original.GetProperty("movedTo").Text("siteCode"), Is.EqualTo(siteB.Code));
            Assert.That(original.GetProperty("pendingPhotoCount").GetInt32(), Is.Zero);
            Assert.That(photo.SiteId, Is.EqualTo(siteB.Id));
            Assert.That(oldPhotos, Is.Zero);
        });
    }

    [Test]
    public async Task A_closed_target_box_refuses_the_move_and_the_original_stays_untouched()
    {
        var chef = await NewChefAsync();
        var from = await OpenBoxAsync(100_000m, holder: chef, site: await NewSiteAsync(chef));
        var to = await OpenBoxAsync(50_000m, holder: chef, site: await NewSiteAsync(chef));
        var spent = await SpendAsync(from, 1_000m);
        await Factory.CloseBoxDirectlyAsync(to.Id);

        await chef.PostAsync($"{ExpenseUrl(from.Id, spent.GetProperty("expense").Id())}/move", new { targetCashBoxId = to.Id, newClientId = Guid.NewGuid() })
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        var original = await ReadExpenseAsync(from, spent.GetProperty("expense").Id());

        Assert.That(original.Text("status"), Is.EqualTo("Submitted"));
    }
}
