using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Cash;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>US-CAI-009 : la direction approuve, demande un complement, rejette ou annule un controle ; jamais sans le droit, jamais sur une version perimee.</summary>
[TestFixture]
public class CashControlTests : CashFixtureBase
{
    private const string AllExpenses = "/api/v1/cash-expenses";

    private static string Act(OpenedBox box, JsonElement result, string action) => $"{ExpenseUrl(box.Id, ExpenseId(result))}/{action}";

    private static Guid ExpenseId(JsonElement result) => result.GetProperty("expense").Id();

    private static string Version(JsonElement result) => result.GetProperty("expense").Text("version");

    private static JsonElement Box(JsonElement result) => result.GetProperty("cashBoxes").EnumerateArray().First();

    [Test]
    public async Task Approving_and_rejecting_move_the_totals_as_the_story_says_and_a_double_press_changes_nothing()
    {
        var box = await OpenBoxAsync(200_000m);
        var first = await SpendAsync(box, 45_000m);
        var second = await SpendAsync(box, 12_500.50m);
        var third = await SpendAsync(box, 8_000m);
        var before = await ReadBoxAsync(box.Id);

        var approved = await Direction.PostAsync(Act(box, first, "approve"), new { version = Version(first) }).ExpectAsync(HttpStatusCode.OK);
        var again = await Direction.PostAsync(Act(box, first, "approve"), new { version = Version(first) }).ExpectAsync(HttpStatusCode.OK);
        var rejected = await Direction.PostAsync(Act(box, third, "reject"), new { version = Version(third), reasonCode = "Unjustified" })
            .ExpectAsync(HttpStatusCode.OK);
        var after = Box(rejected);

        Assert.Multiple(() =>
        {
            Assert.That(before.Amount("balance"), Is.EqualTo(134_499.50m));
            Assert.That(before.GetProperty("toControlCount").GetInt32(), Is.EqualTo(3));
            Assert.That(approved.GetProperty("expense").Text("status"), Is.EqualTo("Approved"));
            Assert.That(approved.GetProperty("expense").GetProperty("review").Text("byName"), Is.EqualTo(Direction.Account.FullName));
            Assert.That(again.GetProperty("expense").Text("version"), Is.EqualTo(approved.GetProperty("expense").Text("version")), "double appui : rien n'est réécrit");
            Assert.That(rejected.GetProperty("expense").Text("status"), Is.EqualTo("Rejected"));
            Assert.That(rejected.GetProperty("expense").GetProperty("review").Text("reasonCode"), Is.EqualTo("Unjustified"));
            Assert.That(after.Amount("balance"), Is.EqualTo(142_499.50m), "le montant rejeté revient au solde : le chef le doit");
            Assert.That(after.Amount("rejectedAmount"), Is.EqualTo(8_000m));
            Assert.That(after.Amount("spentAmount"), Is.EqualTo(57_500.50m));
            Assert.That(after.GetProperty("toControlCount").GetInt32(), Is.EqualTo(1));
            Assert.That(after.Amount("toControlAmount"), Is.EqualTo(12_500.50m));
            Assert.That(second.GetProperty("expense").Text("status"), Is.EqualTo("Submitted"));
        });
    }

    [Test]
    public async Task A_rejection_needs_a_known_reason_and_other_needs_a_note()
    {
        var box = await OpenBoxAsync();
        var spent = await SpendAsync(box, 1_000m);
        var url = Act(box, spent, "reject");

        foreach (var (body, field) in new (object, string)[]
                 {
                     (new { version = Version(spent), reasonCode = (string?)null }, "reasonCode"),
                     (new { version = Version(spent), reasonCode = "Inconnu" }, "reasonCode"),
                     (new { version = Version(spent), reasonCode = "Other" }, "reasonNote"),
                 })
        {
            var problem = await Direction.PostAsync(url, body).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
            Assert.That(problem.ErrorFields(), Does.Contain(field));
        }

        var detail = await ReadExpenseAsync(box, ExpenseId(spent));
        Assert.That(detail.Text("status"), Is.EqualTo("Submitted"), "aucun refus n'a écrit quoi que ce soit");
    }

    [Test]
    public async Task Asking_for_more_information_keeps_the_amount_counted_until_the_chief_answers()
    {
        var box = await OpenBoxAsync(200_000m);
        var spent = await SpendAsync(box, 3_000m);
        var url = Act(box, spent, "request-info");

        await Direction.PostAsync(url, new { version = Version(spent), reasonNote = "  " }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var asked = await Direction.PostAsync(url, new { version = Version(spent), reasonNote = "Photo illisible" }).ExpectAsync(HttpStatusCode.OK);
        var seenByChef = await ReadExpenseAsync(box, ExpenseId(spent));
        await Direction.PostAsync(Act(box, spent, "resubmit"), new { reply = "x" }).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        var answered = await box.Holder.PostAsync(Act(box, spent, "resubmit"), new { reply = "Photo refaite" }).ExpectAsync(HttpStatusCode.OK);
        var twice = await box.Holder.PostAsync(Act(box, spent, "resubmit"), new { reply = "Encore" }).ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(asked.GetProperty("expense").Text("status"), Is.EqualTo("NeedsInfo"));
            Assert.That(Box(asked).Amount("balance"), Is.EqualTo(197_000m), "à compléter : toujours comptée");
            Assert.That(seenByChef.GetProperty("review").Text("note"), Is.EqualTo("Photo illisible"), "le chef voit la demande");
            Assert.That(answered.GetProperty("expense").Text("status"), Is.EqualTo("Submitted"));
            Assert.That(answered.GetProperty("expense").Text("holderReply"), Is.EqualTo("Photo refaite"));
            Assert.That(answered.GetProperty("expense").GetProperty("review").ValueKind, Is.EqualTo(JsonValueKind.Null));
            Assert.That(twice.GetProperty("expense").Text("holderReply"), Is.EqualTo("Photo refaite"), "double appui : la première réponse reste");
        });
    }

    [Test]
    public async Task Undoing_a_review_brings_the_expense_back_and_the_history_keeps_both_decisions()
    {
        var box = await OpenBoxAsync(100_000m);
        var spent = await SpendAsync(box, 10_000m);
        var approved = await Direction.PostAsync(Act(box, spent, "approve"), new { version = Version(spent) }).ExpectAsync(HttpStatusCode.OK);
        var undoUrl = Act(box, spent, "undo-review");

        await Direction.PostAsync(undoUrl, new { version = Version(approved) }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var undone = await Direction.PostAsync(undoUrl, new { version = Version(approved), reasonNote = "Approuvée par erreur" }).ExpectAsync(HttpStatusCode.OK);
        var rejected = await Direction.PostAsync(Act(box, spent, "reject"), new { version = Version(undone), reasonCode = "NotAllowed" }).ExpectAsync(HttpStatusCode.OK);
        var undoneAgain = await Direction.PostAsync(undoUrl, new { version = Version(rejected), reasonNote = "Finalement acceptée" }).ExpectAsync(HttpStatusCode.OK);
        var events = await Factory.DbAsync(db => db.CashEvents.AsNoTracking().Where(row => row.SubjectId == ExpenseId(spent)).ToListAsync());

        Assert.Multiple(() =>
        {
            Assert.That(undone.GetProperty("expense").Text("status"), Is.EqualTo("Submitted"));
            Assert.That(undone.GetProperty("expense").GetProperty("review").ValueKind, Is.EqualTo(JsonValueKind.Null));
            Assert.That(Box(undone).Amount("balance"), Is.EqualTo(90_000m));
            Assert.That(Box(rejected).Amount("balance"), Is.EqualTo(100_000m));
            Assert.That(Box(undoneAgain).Amount("balance"), Is.EqualTo(90_000m));
            Assert.That(
                events.OrderBy(row => row.Id).Select(row => row.Type),
                Is.EqualTo(new[] { CashEventType.Created, CashEventType.Approved, CashEventType.ReviewUndone, CashEventType.Rejected, CashEventType.ReviewUndone }));
        });
    }

    [Test]
    public async Task A_stale_version_conflicts_and_a_batch_answers_expense_by_expense()
    {
        var box = await OpenBoxAsync(500_000m);
        var fine = await SpendAsync(box, 1_000m);
        var corrected = await SpendAsync(box, 2_000m);
        var last = await SpendAsync(box, 3_000m);

        // Le chef corrige entre-temps : la version lue par la direction est perimee.
        var correction = await box.Holder.PutAsync(
            ExpenseUrl(box.Id, ExpenseId(corrected)),
            CorrectionBody(corrected.GetProperty("expense"), body => body["amount"] = 2_200m)).ExpectAsync(HttpStatusCode.OK);
        var conflict = await Direction.PostAsync(Act(box, corrected, "approve"), new { version = Version(corrected) })
            .RefusedAsync(HttpStatusCode.Conflict, "CONFLIT_VERSION");

        var unknown = Guid.NewGuid();
        var batch = await Direction.PostAsync(
            AllExpenses + "/approve",
            new
            {
                items = new[]
                {
                    new { expenseId = ExpenseId(fine), version = Version(fine) },
                    new { expenseId = ExpenseId(corrected), version = Version(corrected) },
                    new { expenseId = unknown, version = "1" },
                    new { expenseId = ExpenseId(last), version = Version(last) },
                },
            }).ExpectAsync(HttpStatusCode.OK);
        var again = await Direction.PostAsync(
            AllExpenses + "/approve",
            new { items = new[] { new { expenseId = ExpenseId(fine), version = Version(fine) } } }).ExpectAsync(HttpStatusCode.OK);
        var results = batch.Array("results").ToDictionary(item => item.GetProperty("expenseId").GetGuid());

        await Direction.PostAsync(AllExpenses + "/approve", new { items = Array.Empty<object>() }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await Direction.PostAsync(
            AllExpenses + "/approve",
            new { items = Enumerable.Range(0, 51).Select(_ => new { expenseId = Guid.NewGuid(), version = "1" }).ToArray() })
            .RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");

        Assert.Multiple(() =>
        {
            Assert.That(conflict.GetProperty("current").Amount("amount"), Is.EqualTo(2_200m), "la dépense actuelle est renvoyée");
            Assert.That(correction.GetProperty("expense").Amount("amount"), Is.EqualTo(2_200m));
            Assert.That(results[ExpenseId(fine)].Text("status"), Is.EqualTo("applied"));
            Assert.That(results[ExpenseId(corrected)].Text("status"), Is.EqualTo("rejected"));
            Assert.That(results[ExpenseId(corrected)].Text("code"), Is.EqualTo("CONFLIT_VERSION"));
            Assert.That(results[unknown].Text("code"), Is.EqualTo("INTROUVABLE"));
            Assert.That(results[ExpenseId(last)].Text("status"), Is.EqualTo("applied"), "le refus d'une dépense n'empêche pas les autres");
            Assert.That(again.Array("results").Single().Text("status"), Is.EqualTo("duplicate"));
        });
    }

    [Test]
    public async Task Only_a_controller_lists_and_controls_and_the_list_is_filtered_and_sorted()
    {
        var box = await OpenBoxAsync(500_000m);
        var small = await SpendAsync(box, 1_000m);
        var big = await SpendAsync(box, 9_000m, date: Today.AddDays(-2));
        var cancelled = await SpendAsync(box, 500m);
        await box.Holder.PostAsync(
            $"{ExpenseUrl(box.Id, ExpenseId(cancelled))}/cancel", new { reasonCode = "EntryError" }).ExpectAsync(HttpStatusCode.OK);
        var holder = box.Holder.Account.Id;

        var oldestFirst = await Direction.GetAsync($"{AllExpenses}?holderUserId={holder}").ExpectAsync(HttpStatusCode.OK);
        var biggestFirst = await Direction.GetAsync($"{AllExpenses}?holderUserId={holder}&sort=-amount").ExpectAsync(HttpStatusCode.OK);
        var approved = await Direction.GetAsync($"{AllExpenses}?holderUserId={holder}&status=Approved").ExpectAsync(HttpStatusCode.OK);

        await box.Holder.GetAsync(AllExpenses).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await box.Holder.PostAsync(Act(box, small, "approve"), new { version = Version(small) }).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await box.Holder.PostAsync(AllExpenses + "/approve", new { items = new[] { new { expenseId = ExpenseId(small), version = Version(small) } } })
            .RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await Direction.GetAsync($"{AllExpenses}?status=Inconnu").RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await Direction.GetAsync($"{AllExpenses}?sort=amount").RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");

        Assert.Multiple(() =>
        {
            Assert.That(oldestFirst.Array("items").Select(item => item.Amount("amount")), Is.EqualTo(new[] { 9_000m, 1_000m }), "plus anciennes d'abord, annulée exclue");
            Assert.That(biggestFirst.Array("items").First().Amount("amount"), Is.EqualTo(9_000m));
            Assert.That(oldestFirst.GetProperty("totalCount").GetInt32(), Is.EqualTo(2));
            Assert.That(approved.Array("items"), Is.Empty);
            Assert.That(big.GetProperty("expense").Text("status"), Is.EqualTo("Submitted"));
        });
    }
}
