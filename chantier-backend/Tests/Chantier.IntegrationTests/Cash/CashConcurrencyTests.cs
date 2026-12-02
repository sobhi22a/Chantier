using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Cash;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>
/// RQ-01 : ecritures simultanees sur une vraie base (<c>READ_COMMITTED_SNAPSHOT</c>) : le verrou par caisse les met en file, le solde reste exact, les numeros
/// uniques. Les croisements sont repetes : une course ne se montre que si les requetes se chevauchent.
/// </summary>
[TestFixture]
public class CashConcurrencyTests : CashFixtureBase
{
    private const int Rounds = 8;

    private static async Task<List<(HttpStatusCode Status, JsonElement Body)>> TogetherAsync(params Func<Task<HttpResponseMessage>>[] calls)
    {
        var responses = await Task.WhenAll(calls.Select(call => Task.Run(call)));
        var results = new List<(HttpStatusCode, JsonElement)>();
        foreach (var response in responses)
        {
            var text = await response.Content.ReadAsStringAsync();
            Assert.That((int)response.StatusCode, Is.LessThan(500), text);
            using var document = JsonDocument.Parse(text.Length == 0 ? "{}" : text);
            results.Add((response.StatusCode, document.RootElement.Clone()));
        }

        return results;
    }

    /// <summary>Le solde stocke est exactement celui des lignes.</summary>
    private async Task AssertConsistentAsync(Guid boxId)
    {
        var (box, funded, spent) = await Factory.DbAsync(async db => (
            await db.CashBoxes.AsNoTracking().SingleAsync(candidate => candidate.Id == boxId),
            await db.CashTransfers.Where(transfer => transfer.CashBoxId == boxId && transfer.Status == CashTransferStatus.Confirmed).SumAsync(transfer => transfer.Amount),
            await db.CashExpenses.Where(expense => expense.CashBoxId == boxId && expense.Status != CashExpenseStatus.Cancelled && expense.Status != CashExpenseStatus.Rejected).SumAsync(expense => expense.Amount)));
        Assert.Multiple(() =>
        {
            Assert.That(box.ReceivedAmount, Is.EqualTo(funded));
            Assert.That(box.SpentAmount, Is.EqualTo(spent));
            Assert.That(box.Balance, Is.EqualTo(funded - spent));
        });
    }

    [Test]
    public async Task Two_simultaneous_expenses_of_3000_on_5000_are_both_counted_and_only_one_is_an_overdraft()
    {
        var holder = await NewChefAsync();
        for (var round = 0; round < Rounds; round++)
        {
            var box = await OpenBoxAsync(5_000m, holder: holder);

            var results = await TogetherAsync(
                () => holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(3_000m, Materials, Today)),
                () => holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(3_000m, Materials, Today)));

            var read = await ReadBoxAsync(box.Id);
            var expenses = results.Select(result => result.Body.GetProperty("expense")).ToList();
            Assert.Multiple(() =>
            {
                Assert.That(results.Select(result => result.Status), Is.All.EqualTo(HttpStatusCode.Created));
                Assert.That(read.Amount("balance"), Is.EqualTo(-1_000m), "CA-CAI-003.11");
                Assert.That(read.Amount("spentAmount"), Is.EqualTo(6_000m));
                Assert.That(expenses.Count(expense => expense.Marks().Contains("Overdraft")), Is.EqualTo(1), "une seule dépassement");
                Assert.That(expenses.Select(expense => expense.Text("number")).Order(), Is.EqualTo(new[] { "DEC-001", "DEC-002" }));
            });
            await AssertConsistentAsync(box.Id);
        }
    }

    [Test]
    public async Task Twenty_parallel_expenses_give_an_exact_balance_and_twenty_numbers_without_hole()
    {
        var box = await OpenBoxAsync(1_000m);

        var results = await TogetherAsync(Enumerable.Range(1, 20)
            .Select(index => (Func<Task<HttpResponseMessage>>)(() => box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(index + 0.05m, Materials, Today))))
            .ToArray());

        var read = await ReadBoxAsync(box.Id);
        var numbers = results.Select(result => result.Body.GetProperty("expense").Text("number")).Order(StringComparer.Ordinal).ToList();
        Assert.Multiple(() =>
        {
            Assert.That(results.Select(result => result.Status), Is.All.EqualTo(HttpStatusCode.Created));
            Assert.That(read.Amount("spentAmount"), Is.EqualTo(211m), "210 + 20 x 0,05");
            Assert.That(read.Amount("balance"), Is.EqualTo(789m));
            Assert.That(numbers, Is.EqualTo(Enumerable.Range(1, 20).Select(number => $"DEC-{number:000}")));
        });
        await AssertConsistentAsync(box.Id);
    }

    [Test]
    public async Task A_confirmation_and_an_expense_at_the_same_time_are_both_counted()
    {
        var holder = await NewChefAsync();
        for (var round = 0; round < Rounds; round++)
        {
            var box = await OpenBoxAsync(1_000m, holder: holder);
            var funding = await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(20_000m, Today)).ExpectAsync(HttpStatusCode.Created);

            var results = await TogetherAsync(
                () => holder.PostAsync(FundingUrl(box.Id, funding.GetProperty("transfer").Id(), "confirm")),
                () => holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(6_000m, Materials, Today)));

            var read = await ReadBoxAsync(box.Id);
            Assert.Multiple(() =>
            {
                Assert.That(results[0].Status, Is.EqualTo(HttpStatusCode.OK));
                Assert.That(results[1].Status, Is.EqualTo(HttpStatusCode.Created));
                Assert.That(read.Amount("balance"), Is.EqualTo(15_000m), "calcul §2 : quel que soit l'ordre");
                Assert.That(read.Amount("pendingFundingAmount"), Is.Zero);
            });
            await AssertConsistentAsync(box.Id);
        }
    }

    [Test]
    public async Task Two_directors_opening_the_same_box_at_once_create_one_box_and_one_funding()
    {
        for (var round = 0; round < Rounds; round++)
        {
            var chef = await NewChefAsync();
            var site = await NewSiteAsync(chef);

            var results = await TogetherAsync(
                () => Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id)),
                () => Admin.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id)));

            var counts = await Factory.DbAsync(async db => (
                await db.CashBoxes.CountAsync(box => box.SiteId == site.Id),
                await db.CashTransfers.CountAsync(transfer => transfer.SiteId == site.Id)));
            Assert.Multiple(() =>
            {
                Assert.That(results.Select(result => result.Status).Order(), Is.EqualTo(new[] { HttpStatusCode.Created, HttpStatusCode.UnprocessableEntity }));
                Assert.That(
                    results.Single(result => result.Status == HttpStatusCode.UnprocessableEntity).Body.Text("code"), Is.EqualTo("CAISSE_DEJA_OUVERTE"));
                Assert.That(counts, Is.EqualTo((1, 1)));
            });
        }
    }

    [Test]
    public async Task The_same_client_id_sent_in_parallel_writes_one_line_of_each_kind()
    {
        for (var round = 0; round < Rounds / 2; round++)
        {
            var chef = await NewChefAsync();
            var site = await NewSiteAsync(chef);
            var opening = OpenBody(chef.Account.Id, site.Id);

            var opened = await TogetherAsync(() => Direction.PostAsync(Boxes, opening), () => Direction.PostAsync(Boxes, opening), () => Direction.PostAsync(Boxes, opening));
            var boxId = opened[0].Body.GetProperty("cashBox").Id();
            var funding = FundingBody(1_000m, Today);
            var funded = await TogetherAsync(() => Direction.PostAsync(FundingsUrl(boxId), funding), () => Direction.PostAsync(FundingsUrl(boxId), funding));
            var expense = ExpenseBody(500m, Materials, Today);
            var spent = await TogetherAsync(() => chef.PostAsync(ExpensesUrl(boxId), expense), () => chef.PostAsync(ExpensesUrl(boxId), expense), () => chef.PostAsync(ExpensesUrl(boxId), expense));

            var counts = await Factory.DbAsync(async db => (
                await db.CashBoxes.CountAsync(box => box.SiteId == site.Id),
                await db.CashTransfers.CountAsync(transfer => transfer.SiteId == site.Id),
                await db.CashExpenses.CountAsync(row => row.SiteId == site.Id),
                await db.CashEvents.CountAsync(row => row.CashBoxId == boxId)));
            Assert.Multiple(() =>
            {
                foreach (var results in new[] { opened, funded, spent })
                {
                    Assert.That(results.Count(result => result.Status == HttpStatusCode.Created), Is.EqualTo(1));
                    Assert.That(results.Count(result => result.Status == HttpStatusCode.OK), Is.EqualTo(results.Count - 1));
                }

                Assert.That(spent.Select(result => result.Body.GetProperty("expense").Text("number")).Distinct(), Is.EqualTo(new[] { "DEC-001" }));
                Assert.That(counts, Is.EqualTo((1, 2, 1, 4)), "caisse, 2 alimentations, 1 dépense, 4 lignes d'historique");
            });
            await AssertConsistentAsync(boxId);
        }
    }

    [Test]
    public async Task Cancelling_twice_at_once_restores_the_balance_only_once()
    {
        var box = await OpenBoxAsync(10_000m);
        var expense = (await SpendAsync(box, 4_000m)).GetProperty("expense");
        var url = $"{ExpenseUrl(box.Id, expense.Id())}/cancel";

        var results = await TogetherAsync(
            () => box.Holder.PostAsync(url, new { reasonCode = "Duplicate" }),
            () => box.Holder.PostAsync(url, new { reasonCode = "Duplicate" }));

        var history = (await ReadExpenseAsync(box, expense.Id())).Array("history").Select(item => item.Text("type"));
        Assert.Multiple(async () =>
        {
            Assert.That(results.Select(result => result.Status), Is.All.EqualTo(HttpStatusCode.OK));
            Assert.That((await ReadBoxAsync(box.Id)).Amount("balance"), Is.EqualTo(10_000m));
            Assert.That(history, Is.EqualTo(new[] { "Created", "Cancelled" }));
        });
    }

    [Test]
    public async Task Expenses_on_two_boxes_of_one_site_never_block_each_other_and_share_the_numbers()
    {
        var first = await NewChefAsync();
        var second = await NewChefAsync();
        var site = await NewSiteAsync(first, second);
        var one = await OpenBoxAsync(holder: first, site: site);
        var two = await OpenBoxAsync(holder: second, site: site);

        var results = await TogetherAsync(Enumerable.Range(0, 20)
            .Select(index => index % 2 == 0 ? one : two)
            .Select(box => (Func<Task<HttpResponseMessage>>)(() => box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(100m, Materials, Today))))
            .ToArray());

        Assert.Multiple(() =>
        {
            Assert.That(results.Select(result => result.Status), Is.All.EqualTo(HttpStatusCode.Created));
            Assert.That(results.Select(result => result.Body.GetProperty("expense").Text("number")), Is.Unique);
        });
        await AssertConsistentAsync(one.Id);
        await AssertConsistentAsync(two.Id);
    }

    [Test]
    public async Task Opening_against_removing_the_assignment_never_leaves_a_box_without_its_holder_on_the_site()
    {
        for (var round = 0; round < Rounds * 2; round++)
        {
            var chef = await NewChefAsync();
            var site = await NewSiteAsync(chef);

            var results = await TogetherAsync(
                () => Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id)),
                () => Admin.DeleteAsync($"/api/v1/sites/{site.Id}/members/{chef.Account.Id}"));

            var state = await Factory.DbAsync(async db => (
                Open: await db.CashBoxes.AnyAsync(box => box.SiteId == site.Id),
                Assigned: await db.SiteMembers.AnyAsync(member => member.SiteId == site.Id)));
            if (results[0].Status == HttpStatusCode.Created)
            {
                Assert.That(results[1].Body.Text("code"), Is.EqualTo("CAISSE_OUVERTE_SUR_CHANTIER"));
                Assert.That(state, Is.EqualTo((true, true)));
            }
            else
            {
                Assert.That(results[0].Body.Text("code"), Is.EqualTo("CHEF_NON_AFFECTE"));
                Assert.That(results[1].Status, Is.EqualTo(HttpStatusCode.NoContent));
                Assert.That(state, Is.EqualTo((false, false)));
            }
        }
    }

    [Test]
    public async Task Opening_against_archiving_the_site_never_leaves_an_open_box_on_an_archived_site()
    {
        for (var round = 0; round < Rounds; round++)
        {
            var chef = await NewChefAsync();
            var site = await NewSiteAsync(chef);

            var results = await TogetherAsync(
                () => Direction.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id)),
                () => Admin.PostAsync($"/api/v1/sites/{site.Id}/archive"));

            var state = await Factory.DbAsync(async db => (
                Open: await db.CashBoxes.AnyAsync(box => box.SiteId == site.Id),
                Archived: await db.Sites.AnyAsync(row => row.Id == site.Id && row.ArchivedAt != null)));
            Assert.That(state.Open && state.Archived, Is.False);
            Assert.That(
                results[0].Status == HttpStatusCode.Created ? results[1].Body.Text("code") : results[0].Body.Text("code"),
                Is.EqualTo(results[0].Status == HttpStatusCode.Created ? "CAISSE_OUVERTE_SUR_CHANTIER" : "CHANTIER_ARCHIVE"));
        }
    }

    [Test]
    public async Task A_threshold_change_during_expenses_ends_in_a_success_or_a_version_conflict_never_a_wrong_balance()
    {
        var box = await OpenBoxAsync(10_000m);
        for (var round = 0; round < Rounds; round++)
        {
            var version = (await ReadBoxAsync(box.Id)).Text("version");

            var results = await TogetherAsync(
                () => Direction.PutAsync($"{BoxUrl(box.Id)}/threshold", new { version, lowBalanceThreshold = 100m + round }),
                () => box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(10m, Materials, Today)));

            Assert.That(results[0].Status, Is.EqualTo(HttpStatusCode.OK).Or.EqualTo(HttpStatusCode.Conflict));
            Assert.That(results[1].Status, Is.EqualTo(HttpStatusCode.Created));
        }

        await AssertConsistentAsync(box.Id);
    }
}
