using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Cash;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>US-CAI-003 a 006 : saisie, depassement, personne payee, justificatif, correction, annulation, doublons et journal.</summary>
[TestFixture]
public class CashExpenseTests : CashFixtureBase
{
    [Test]
    public async Task An_expense_gets_its_number_lowers_the_balance_of_its_box_only_and_keeps_who_entered_it()
    {
        var holder = await NewChefAsync();
        var box = await OpenBoxAsync(200_000m, holder: holder);
        var other = await OpenBoxAsync(60_000m, holder: holder);
        var body = ExpenseBody(45_000m, Materials, Today, overrides: fields =>
        {
            fields["beneficiaryName"] = " Quincaillerie Lambda ";
            fields["noProofReasonCode"] = null;
            fields["withPhoto"] = true;
            fields["clientCreatedAt"] = "2026-11-24T10:15:00Z";
        });

        var response = await holder.PostAsync(ExpensesUrl(box.Id), body);
        var result = await response.JsonAsync();
        var expense = result.GetProperty("expense");
        var again = await holder.PostAsync(ExpensesUrl(box.Id), body).ExpectAsync(HttpStatusCode.OK);
        var elsewhere = await holder.PostAsync(ExpensesUrl(other.Id), body).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");

        Assert.Multiple(async () =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(response.Headers.Location!.ToString(), Does.EndWith(expense.Id().ToString()));
            Assert.That(expense.Text("number"), Is.EqualTo("DEC-001"));
            Assert.That(expense.Text("status"), Is.EqualTo("Submitted"));
            Assert.That(expense.Text("siteCode"), Is.EqualTo(box.Site.Code), "le chantier est celui de la caisse");
            Assert.That(expense.Text("beneficiaryName"), Is.EqualTo("Quincaillerie Lambda"));
            Assert.That(expense.Marks(), Is.EqualTo(new[] { "PhotoPending" }));
            Assert.That(expense.Text("createdByName"), Is.EqualTo(holder.Account.FullName));
            Assert.That(expense.Array("history").Single().Text("type"), Is.EqualTo("Created"));
            Assert.That(expense.Array("history").Single().Text("deviceAt"), Does.StartWith("2026-11-24T10:15"));
            Assert.That(result.Array("cashBoxes").Single().Amount("balance"), Is.EqualTo(155_000m));
            Assert.That((await ReadBoxAsync(other.Id)).Amount("balance"), Is.EqualTo(60_000m));
            Assert.That(again.GetProperty("expense").Id(), Is.EqualTo(expense.Id()));
            Assert.That(elsewhere.ErrorFields(), Is.EqualTo(new[] { "clientId" }));
            Assert.That(await Factory.DbAsync(db => db.CashExpenses.CountAsync(row => row.CashBoxId == box.Id || row.CashBoxId == other.Id)), Is.EqualTo(1));
        });
    }

    [Test]
    public async Task Story_cases_2_overdraft_stays_after_a_funding_and_three_thirds_leave_one_centime()
    {
        var box = await OpenBoxAsync(5_000m);

        var overdraft = await SpendAsync(box, 6_000m);
        var funding = await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(20_000m, Today)).ExpectAsync(HttpStatusCode.Created);
        var pending = await ReadBoxAsync(box.Id);
        var confirmed = await box.Holder.PostAsync(FundingUrl(box.Id, funding.GetProperty("transfer").Id(), "confirm")).ExpectAsync(HttpStatusCode.OK);
        var after = await ReadExpenseAsync(box, overdraft.GetProperty("expense").Id());

        var thirds = await OpenBoxAsync(100m);
        for (var index = 0; index < 3; index++)
        {
            await SpendAsync(thirds, 33.33m);
        }

        Assert.Multiple(async () =>
        {
            Assert.That(overdraft.Array("cashBoxes").Single().Amount("balance"), Is.EqualTo(-1_000m));
            Assert.That(overdraft.Array("cashBoxes").Single().Marks(), Is.EquivalentTo(new[] { "Negative", "Overdraft" }));
            Assert.That(overdraft.GetProperty("expense").Marks(), Does.Contain("Overdraft"));
            Assert.That(pending.Amount("balance"), Is.EqualTo(-1_000m));
            Assert.That(confirmed.GetProperty("cashBox").Amount("balance"), Is.EqualTo(19_000m));
            Assert.That(confirmed.GetProperty("cashBox").Marks(), Is.EqualTo(new[] { "Overdraft" }), "la marque reste");
            Assert.That(after.Marks(), Does.Contain("Overdraft"));
            Assert.That((await ReadBoxAsync(thirds.Id)).Amount("balance"), Is.EqualTo(0.01m));
        });
    }

    [Test]
    public async Task The_input_rules_refuse_with_the_field_and_write_nothing()
    {
        var box = await OpenBoxAsync();
        var url = ExpensesUrl(box.Id);
        Dictionary<string, object?> With(Action<Dictionary<string, object?>> change, Guid? category = null)
            => ExpenseBody(100m, category ?? Materials, Today, overrides: change);

        foreach (var (body, field) in new (Dictionary<string, object?>, string)[]
                 {
                     (With(b => b["amount"] = null), "amount"),
                     (With(b => b["amount"] = 0m), "amount"),
                     (With(b => b["amount"] = -5m), "amount"),
                     (With(b => b["amount"] = 100.005m), "amount"),
                     (With(b => b["categoryId"] = null), "categoryId"),
                     (With(b => b["categoryId"] = Guid.NewGuid()), "categoryId"),
                     (With(_ => { }, Misc), "note"),
                     (With(_ => { }, Advance), "tierId"),
                     (With(b => b["tierId"] = Guid.NewGuid()), "tierId"),
                     (With(b => b["noProofReasonCode"] = "Autre"), "noProofReasonCode"),
                     (With(b => b["noProofReasonCode"] = "Other"), "note"),
                     (With(b => b["note"] = new string('x', 201)), "note"),
                     (With(b => b["beneficiaryName"] = new string('x', 101)), "beneficiaryName"),
                 })
        {
            var problem = await box.Holder.PostAsync(url, body).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
            Assert.That(problem.ErrorFields(), Does.Contain(field), field);
        }

        foreach (var date in new object?[] { Day(Today.AddDays(1)), "../11/2026", "2026-11-31", null })
        {
            await box.Holder.PostAsync(url, With(b => b["date"] = date)).RefusedAsync(HttpStatusCode.BadRequest, "DATE_INVALIDE");
        }

        await box.Holder.PostAsync(url, With(b => b["noProofReasonCode"] = null)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE");

        Assert.Multiple(async () =>
        {
            Assert.That(await Factory.DbAsync(db => db.CashExpenses.CountAsync(row => row.CashBoxId == box.Id)), Is.Zero);
            Assert.That((await SpendAsync(box, 1m)).GetProperty("expense").Text("number"), Is.EqualTo("DEC-001"), "aucun numéro consommé");
        });
    }

    [Test]
    public async Task A_person_paid_must_be_on_the_site_of_the_box_at_the_date_of_the_expense()
    {
        var holder = await NewChefAsync();
        var box = await OpenBoxAsync(holder: holder);
        var elsewhere = await OpenBoxAsync(holder: holder);
        var person = await NewPersonAsync(holder, box.Site.Id, "Rachid Fictif");
        var stranger = await NewPersonAsync(holder, elsewhere.Site.Id, "Autre Fictif");
        Dictionary<string, object?> Body(Guid tier, DateOnly date, decimal amount = 5_000m) => ExpenseBody(amount, Advance, date, overrides: fields =>
        {
            fields["tierId"] = tier;
            fields["beneficiaryName"] = "Nom tapé à la main";
        });

        await holder.PostAsync(ExpensesUrl(box.Id), Body(stranger, Today)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "OUVRIER_NON_AFFECTE");
        // Affectation saisie apres la date de la depense : acceptee (rattachement d'un journalier, CA-CAI-005.10).
        var advance = await holder.PostAsync(ExpensesUrl(box.Id), Body(person, Today.AddDays(-5))).ExpectAsync(HttpStatusCode.Created);

        // Retiree aujourd'hui : acceptee pour une depense jusqu'a aujourd'hui ; retiree avant la date : refusee.
        Assert.That((await holder.DeleteAsync($"{SitesTestKit.SiteBase}/{box.Site.Id}/tiers/{person}")).StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        await holder.PostAsync(ExpensesUrl(box.Id), Body(person, Today, 100m)).ExpectAsync(HttpStatusCode.Created);
        await Factory.DbAsync(db => db.SiteTiers.IgnoreQueryFilters().Where(link => link.TierId == person && link.SiteId == box.Site.Id)
            .ExecuteUpdateAsync(set => set.SetProperty(link => link.DeletedAt, Factory.Time.GetUtcNow().AddDays(-10))));
        await holder.PostAsync(ExpensesUrl(box.Id), Body(person, Today.AddDays(-5), 200m)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "OUVRIER_NON_AFFECTE");
        await holder.PostAsync(ExpensesUrl(box.Id), Body(person, Today.AddDays(-10), 300m)).ExpectAsync(HttpStatusCode.Created);

        Assert.Multiple(() =>
        {
            Assert.That(advance.GetProperty("expense").Text("beneficiaryName"), Is.EqualTo("Rachid Fictif"), "rempli par le serveur");
            Assert.That(advance.GetProperty("expense").GetProperty("tierId").GetGuid(), Is.EqualTo(person));
        });
    }

    [Test]
    public async Task A_casual_worker_is_later_attached_to_the_person_by_a_correction_which_keeps_the_old_values()
    {
        var box = await OpenBoxAsync();
        var casual = (await SpendAsync(box, 5_000m, category: Casual, overrides: body => body["beneficiaryName"] = "Journalier de passage"))
            .GetProperty("expense");
        var before = await box.Holder.GetAsync($"{Check}?date={Day(Today)}&tierId={Guid.NewGuid()}").ExpectAsync(HttpStatusCode.OK);
        var person = await NewPersonAsync(box.Holder, box.Site.Id);
        var body = CorrectionBody(casual, fields =>
        {
            fields["categoryId"] = Advance;
            fields["tierId"] = person;
        });

        var corrected = (await box.Holder.PutAsync(ExpenseUrl(box.Id, casual.Id()), body).ExpectAsync(HttpStatusCode.OK)).GetProperty("expense");
        var stale = await box.Holder.PutAsync(ExpenseUrl(box.Id, casual.Id()), body).RefusedAsync(HttpStatusCode.Conflict, "CONFLIT_VERSION");
        var unchanged = (await box.Holder.PutAsync(ExpenseUrl(box.Id, casual.Id()), CorrectionBody(corrected)).ExpectAsync(HttpStatusCode.OK)).GetProperty("expense");
        var advances = await box.Holder.GetAsync($"{Check}?date={Day(Today)}&tierId={person}").ExpectAsync(HttpStatusCode.OK);
        var update = corrected.Array("history").Last();
        var changed = update.Array("changes").ToDictionary(change => change.Text("field"));

        Assert.Multiple(() =>
        {
            Assert.That(before.Amount("advancesThisMonth"), Is.Zero, "tant qu'elle n'est pas rattachée, elle n'est pas une avance");
            Assert.That(corrected.Text("number"), Is.EqualTo(casual.Text("number")));
            Assert.That(corrected.Text("beneficiaryName"), Is.EqualTo("Rachid Fictif"));
            Assert.That(advances.Amount("advancesThisMonth"), Is.EqualTo(5_000m));
            Assert.That(update.Text("type"), Is.EqualTo("Updated"));
            Assert.That(changed["beneficiaryName"].Text("old"), Is.EqualTo("Journalier de passage"));
            Assert.That(changed.Keys, Is.EquivalentTo(new[] { "categoryId", "tierId", "beneficiaryName" }));
            Assert.That(stale.GetProperty("current").Text("version"), Is.EqualTo(corrected.Text("version")));
            Assert.That(unchanged.Text("version"), Is.EqualTo(corrected.Text("version")), "rien ne change : rien n'est écrit");
        });
    }

    [Test]
    public async Task A_correction_recomputes_the_balance_and_the_overdraft_mark_of_this_expense_only()
    {
        var box = await OpenBoxAsync(10_000m);
        var first = (await SpendAsync(box, 12_000m)).GetProperty("expense");
        var second = (await SpendAsync(box, 1_000m)).GetProperty("expense");

        var lowered = await box.Holder.PutAsync(ExpenseUrl(box.Id, first.Id()), CorrectionBody(first, body => body["amount"] = 2_000m)).ExpectAsync(HttpStatusCode.OK);
        var other = await ReadExpenseAsync(box, second.Id());

        Assert.Multiple(() =>
        {
            Assert.That(first.Marks(), Does.Contain("Overdraft"));
            Assert.That(lowered.GetProperty("expense").Marks(), Does.Not.Contain("Overdraft"));
            Assert.That(lowered.Array("cashBoxes").Single().Amount("balance"), Is.EqualTo(7_000m));
            Assert.That(other.Marks(), Does.Contain("Overdraft"), "les autres opérations ne changent pas la marque");
            Assert.That(lowered.Array("cashBoxes").Single().Marks(), Is.EqualTo(new[] { "Overdraft" }));
        });
    }

    [Test]
    public async Task A_cancellation_needs_a_reason_keeps_the_line_and_a_controlled_expense_is_locked()
    {
        var box = await OpenBoxAsync(10_000m);
        var expense = (await SpendAsync(box, 4_000m)).GetProperty("expense");
        var url = $"{ExpenseUrl(box.Id, expense.Id())}/cancel";
        await box.Holder.PostAsync(url, new { reasonCode = "Other" }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await box.Holder.PostAsync(url, new { reasonCode = "Nope" }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");

        var cancelled = await box.Holder.PostAsync(url, new { reasonCode = "GoodsReturned" }).ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(url, new { reasonCode = "GoodsReturned" }).ExpectAsync(HttpStatusCode.OK);
        var line = cancelled.GetProperty("expense");
        await box.Holder.PutAsync(ExpenseUrl(box.Id, expense.Id()), CorrectionBody(line)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");
        var next = await SpendAsync(box, 1m);

        foreach (var status in new[] { CashExpenseStatus.Approved, CashExpenseStatus.Rejected })
        {
            var locked = (await SpendAsync(box, 10m)).GetProperty("expense");
            await Factory.SetExpenseStatusAsync(locked.Id(), status);
            var current = await ReadExpenseAsync(box, locked.Id());
            await box.Holder.PutAsync(ExpenseUrl(box.Id, locked.Id()), CorrectionBody(current, body => body["amount"] = 11m))
                .RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");
            await box.Holder.PostAsync($"{ExpenseUrl(box.Id, locked.Id())}/cancel", new { reasonCode = "EntryError" })
                .RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");
        }

        var toComplete = (await SpendAsync(box, 20m)).GetProperty("expense");
        await Factory.SetExpenseStatusAsync(toComplete.Id(), CashExpenseStatus.NeedsInfo);
        var listed = (await box.Holder.GetAsync(BoxUrl(box.Id)).ExpectAsync(HttpStatusCode.OK)).Array("expensesToComplete");
        var completed = await box.Holder.PutAsync(
            ExpenseUrl(box.Id, toComplete.Id()), CorrectionBody(await ReadExpenseAsync(box, toComplete.Id()), body => body["note"] = "Complément"))
            .ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(line.Text("status"), Is.EqualTo("Cancelled"));
            Assert.That(line.Text("number"), Is.EqualTo("DEC-001"));
            Assert.That(line.GetProperty("cancellation").Text("reasonCode"), Is.EqualTo("GoodsReturned"));
            Assert.That(line.Marks(), Is.Empty);
            Assert.That(cancelled.Array("cashBoxes").Single().Amount("balance"), Is.EqualTo(10_000m));
            Assert.That(next.GetProperty("expense").Text("number"), Is.EqualTo("DEC-002"), "numéro non réutilisé");
            Assert.That(listed.Single().Id(), Is.EqualTo(toComplete.Id()));
            Assert.That(completed.GetProperty("expense").Text("status"), Is.EqualTo("NeedsInfo"), "le statut ne change pas");
        });
    }

    [Test]
    public async Task A_closed_box_is_read_only_but_a_resend_still_answers()
    {
        var box = await OpenBoxAsync();
        var body = ExpenseBody(100m, Materials, Today);
        var expense = (await box.Holder.PostAsync(ExpensesUrl(box.Id), body).ExpectAsync(HttpStatusCode.Created)).GetProperty("expense");
        await Factory.CloseBoxDirectlyAsync(box.Id);

        await box.Holder.PostAsync(ExpensesUrl(box.Id), body).ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(100m, Materials, Today)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        await box.Holder.PutAsync(ExpenseUrl(box.Id, expense.Id()), CorrectionBody(expense)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        await box.Holder.PostAsync($"{ExpenseUrl(box.Id, expense.Id())}/cancel", new { reasonCode = "EntryError" }).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        await box.Holder.GetAsync(ExpenseUrl(box.Id, expense.Id())).ExpectAsync(HttpStatusCode.OK);
        await box.Holder.GetAsync(ExpenseUrl(box.Id, Guid.NewGuid())).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
    }

    [Test]
    public async Task A_deactivated_category_is_refused_on_a_new_entry_but_kept_by_a_correction()
    {
        var box = await OpenBoxAsync();
        var category = await Factory.DbAsync(db => db.CashCategories.Where(row => row.NameFr == "Carburant").Select(row => row.Id).SingleAsync());
        var expense = (await SpendAsync(box, 100m, category: category)).GetProperty("expense");
        await Factory.DbAsync(db => db.CashCategories.Where(row => row.Id == category).ExecuteUpdateAsync(set => set.SetProperty(row => row.IsActive, false)));
        try
        {
            var problem = await box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(100m, category, Today)).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
            await box.Holder.PutAsync(ExpenseUrl(box.Id, expense.Id()), CorrectionBody(expense, body => body["amount"] = 90m)).ExpectAsync(HttpStatusCode.OK);
            var active = (await box.Holder.GetAsync(Categories).ExpectAsync(HttpStatusCode.OK)).Array("items");
            var all = (await box.Holder.GetAsync($"{Categories}?includeInactive=true").ExpectAsync(HttpStatusCode.OK)).Array("items");

            Assert.Multiple(() =>
            {
                Assert.That(problem.ErrorFields(), Is.EqualTo(new[] { "categoryId" }));
                Assert.That(active, Has.Length.EqualTo(9));
                Assert.That(all, Has.Length.EqualTo(10));
            });
        }
        finally
        {
            await Factory.DbAsync(db => db.CashCategories.Where(row => row.Id == category).ExecuteUpdateAsync(set => set.SetProperty(row => row.IsActive, true)));
        }
    }

    [Test]
    public async Task Possible_duplicates_are_looked_for_on_all_my_boxes_and_never_block()
    {
        var holder = await NewChefAsync();
        var first = await OpenBoxAsync(holder: holder);
        var second = await OpenBoxAsync(holder: holder);
        var someoneElse = await OpenBoxAsync();
        await SpendAsync(someoneElse, 700m, overrides: body => body["beneficiaryName"] = "Transporteur Kappa");
        var one = (await SpendAsync(first, 700m, category: Materials, overrides: body => body["beneficiaryName"] = "Transporteur Kappa")).GetProperty("expense");
        var check = $"{Check}?date={Day(Today)}&amount=700&categoryId={Materials}";

        var found = await holder.GetAsync(check + "&beneficiaryName=transporteur%20KAPPA").ExpectAsync(HttpStatusCode.OK);
        var otherPayee = await holder.GetAsync(check + "&beneficiaryName=Quincaillerie").ExpectAsync(HttpStatusCode.OK);
        var excluded = await holder.GetAsync(check + $"&excludeExpenseId={one.Id()}").ExpectAsync(HttpStatusCode.OK);
        var withoutAmount = await holder.GetAsync($"{Check}?date={Day(Today)}").ExpectAsync(HttpStatusCode.OK);
        var two = (await SpendAsync(second, 700m)).GetProperty("expense");
        var marked = await ReadExpenseAsync(first, one.Id());
        await holder.PostAsync($"{ExpenseUrl(second.Id, two.Id())}/cancel", new { reasonCode = "Duplicate" }).ExpectAsync(HttpStatusCode.OK);
        var cleared = await ReadExpenseAsync(first, one.Id());
        await holder.GetAsync(Check).RefusedAsync(HttpStatusCode.BadRequest, "DATE_INVALIDE");
        await holder.GetAsync($"{Check}?date={Day(Today)}&amount=1.005").RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");

        Assert.Multiple(() =>
        {
            Assert.That(found.Array("duplicates").Single().Text("number"), Is.EqualTo(one.Text("number")), "la caisse d'un autre n'est pas regardée");
            Assert.That(found.Array("duplicates").Single().Text("siteCode"), Is.EqualTo(first.Site.Code));
            Assert.That(found.GetProperty("advancesThisMonth").ValueKind, Is.EqualTo(JsonValueKind.Null));
            Assert.That(otherPayee.Array("duplicates"), Is.Empty);
            Assert.That(excluded.Array("duplicates"), Is.Empty);
            Assert.That(withoutAmount.Array("duplicates"), Is.Empty);
            Assert.That(two.Marks(), Does.Contain("PossibleDuplicate"));
            Assert.That(marked.Marks(), Does.Contain("PossibleDuplicate"));
            Assert.That(cleared.Marks(), Does.Not.Contain("PossibleDuplicate"));
        });
    }

    [Test]
    public async Task Story_case_5_the_reminder_adds_the_counted_advances_of_the_month_on_all_my_boxes()
    {
        var holder = await NewChefAsync();
        var k1 = await OpenBoxAsync(holder: holder);
        var k2 = await OpenBoxAsync(holder: holder);
        var person = await NewPersonAsync(holder, k1.Site.Id);
        await holder.PutAsync($"{SitesTestKit.SiteBase}/{k2.Site.Id}/tiers/{person}").ExpectAsync(HttpStatusCode.Created);
        var date = new DateOnly(Today.Year, Today.Month, 1);
        void For(Dictionary<string, object?> body) => body["tierId"] = person;
        await SpendAsync(k1, 5_000m, For, Advance, date);
        var cancelled = (await SpendAsync(k1, 2_000m, For, Advance, date)).GetProperty("expense").Id();
        await holder.PostAsync($"{ExpenseUrl(k1.Id, cancelled)}/cancel", new { reasonCode = "EntryError" }).ExpectAsync(HttpStatusCode.OK);
        await SpendAsync(k2, 3_000m, For, Advance, date);
        await SpendAsync(k2, 999m, For, Advance, date.AddDays(-1));

        var reminder = await holder.GetAsync($"{Check}?date={Day(date)}&tierId={person}&amount=5000&categoryId={Advance}").ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(reminder.Amount("advancesThisMonth"), Is.EqualTo(8_000m), "5 000 + 3 000 ; annulée et mois précédent exclus");
            Assert.That(reminder.Array("duplicates").Single().Amount("amount"), Is.EqualTo(5_000m));
        });
    }

    [Test]
    public async Task The_ledger_is_ordered_by_operation_date_then_arrival_with_the_balance_after_each_line()
    {
        var box = await OpenBoxAsync(10_000m);
        var late = (await SpendAsync(box, 1_000m, date: Today)).GetProperty("expense");
        var early = (await SpendAsync(box, 2_000m, date: Today.AddDays(-10), category: Transport)).GetProperty("expense");
        var cancelled = (await SpendAsync(box, 500m, date: Today)).GetProperty("expense");
        await box.Holder.PostAsync($"{ExpenseUrl(box.Id, cancelled.Id())}/cancel", new { reasonCode = "EntryError" }).ExpectAsync(HttpStatusCode.OK);
        await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(300m, Today)).ExpectAsync(HttpStatusCode.Created);

        async Task<JsonElement> Ledger(string query = "") => await box.Holder.GetAsync(LedgerUrl(box.Id) + query).ExpectAsync(HttpStatusCode.OK);
        var all = await Ledger();
        var lines = all.Array("items");

        Assert.Multiple(async () =>
        {
            Assert.That(lines.Select(line => line.Text("number")), Is.EqualTo(new[] { "ALM-002", "DEC-003", "DEC-001", "ALM-001", "DEC-002" }));
            Assert.That(lines.Select(line => line.Amount("effect")), Is.EqualTo(new[] { 0m, 0m, -1_000m, 10_000m, -2_000m }));
            Assert.That(lines.Select(line => line.Amount("balanceAfter")), Is.EqualTo(new[] { 7_000m, 7_000m, 7_000m, 8_000m, -2_000m }));
            Assert.That(lines[0].Amount("balanceAfter"), Is.EqualTo((await ReadBoxAsync(box.Id)).Amount("balance")), "le dernier solde est celui de la caisse");
            Assert.That(lines[4].Marks(), Is.EquivalentTo(new[] { "Old", "NoProof" }), "dépense du passé, sans reçu ; le solde était déjà négatif à sa date mais seule l'arrivée compte pour le dépassement");
            Assert.That(lines[3].Text("kind"), Is.EqualTo("Funding"));

            var paged = await Ledger("?pageSize=2&page=2");
            Assert.That(paged.GetProperty("totalCount").GetInt32(), Is.EqualTo(5));
            Assert.That(paged.Array("items").Select(line => line.Text("number")), Is.EqualTo(new[] { "DEC-001", "ALM-001" }));

            var transport = (await Ledger($"?categoryId={Transport}")).Array("items");
            Assert.That(transport.Single().Id(), Is.EqualTo(early.Id()));
            Assert.That(transport.Single().Amount("balanceAfter"), Is.EqualTo(-2_000m), "solde du journal complet, avant filtres");
            Assert.That((await Ledger("?status=Cancelled")).Array("items").Single().Id(), Is.EqualTo(cancelled.Id()));
            Assert.That((await Ledger("?kind=Funding")).Array("items"), Has.Length.EqualTo(2));
            Assert.That((await Ledger("?noProof=true")).Array("items").Select(line => line.Id()), Is.EquivalentTo(new[] { late.Id(), early.Id() }));
            Assert.That((await Ledger($"?from={Day(Today)}&to={Day(Today)}")).Array("items"), Has.Length.EqualTo(4));
            Assert.That((await Ledger($"?month={Today.AddDays(-10):yyyy-MM}")).Array("items").Select(line => line.Id()), Does.Contain(early.Id()));
        });

        await box.Holder.GetAsync(LedgerUrl(box.Id) + "?status=Nope").RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await box.Holder.GetAsync(LedgerUrl(box.Id) + "?pageSize=201").RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await box.Holder.GetAsync(LedgerUrl(box.Id) + "?month=2026").RefusedAsync(HttpStatusCode.BadRequest, "DATE_INVALIDE");
    }

    [Test]
    public async Task No_amount_beneficiary_nor_note_reaches_the_logs()
    {
        var box = await OpenBoxAsync(87_654.32m);
        await SpendAsync(box, 98_765.43m, body =>
        {
            body["beneficiaryName"] = "Beneficiaire-Secret";
            body["note"] = "Remarque-Secrete";
        });
        await box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(1.005m, Materials, Today, overrides: body => body["note"] = "Remarque-Secrete"))
            .ExpectAsync(HttpStatusCode.BadRequest);
        // L'aide a la saisie passe le montant et le beneficiaire dans l'adresse : l'application ne journalise pas la chaine de requete.
        await box.Holder.GetAsync($"{Check}?date={Day(Today)}&amount=98765.43&categoryId={Materials}&beneficiaryName=Beneficiaire-Secret")
            .ExpectAsync(HttpStatusCode.OK);

        var logs = Factory.Logs.AllText;

        Assert.That(logs, Does.Not.Contain("Beneficiaire-Secret").And.Not.Contain("Remarque-Secrete")
            .And.Not.Contain("98765.43").And.Not.Contain("98765,43").And.Not.Contain("87654.32").And.Not.Contain("87654,32"));
    }
}
