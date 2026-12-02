using System.Net;
using System.Text.Json;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>US-CAI-002 : alimenter (direction non affectee, RQ-15), confirmer, contester, annuler, doublons et refus.</summary>
[TestFixture]
public class CashFundingTests : CashFixtureBase
{
    [Test]
    public async Task A_funding_changes_the_balance_only_when_the_holder_confirms_it()
    {
        var box = await OpenBoxAsync(142_499.50m);

        var funded = await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(50_000m, Today, overrides: body => body["reference"] = " CHQ-12 "))
            .ExpectAsync(HttpStatusCode.Created);
        var transfer = funded.GetProperty("transfer");
        var confirmed = await box.Holder.PostAsync(FundingUrl(box.Id, transfer.Id(), "confirm")).ExpectAsync(HttpStatusCode.OK);
        var twice = await box.Holder.PostAsync(FundingUrl(box.Id, transfer.Id(), "confirm")).ExpectAsync(HttpStatusCode.OK);
        await Direction.PostAsync(FundingUrl(box.Id, transfer.Id(), "cancel"), new { reasonNote = "Erreur" })
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");
        await box.Holder.PostAsync(FundingUrl(box.Id, transfer.Id(), "dispute"), new { reasonCode = "NothingReceived" })
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");

        Assert.Multiple(() =>
        {
            Assert.That(transfer.Text("number"), Is.EqualTo("ALM-002"));
            Assert.That(transfer.Text("reference"), Is.EqualTo("CHQ-12"));
            Assert.That(transfer.Text("createdByName"), Is.EqualTo(Direction.Account.FullName), "« Remis par »");
            Assert.That(funded.GetProperty("cashBox").Amount("balance"), Is.EqualTo(142_499.50m));
            Assert.That(funded.GetProperty("cashBox").Amount("pendingFundingAmount"), Is.EqualTo(50_000m));
            Assert.That(confirmed.GetProperty("cashBox").Amount("balance"), Is.EqualTo(192_499.50m));
            Assert.That(confirmed.GetProperty("transfer").Text("status"), Is.EqualTo("Confirmed"));
            Assert.That(confirmed.GetProperty("transfer").Text("confirmedByName"), Is.EqualTo(box.Holder.Account.FullName));
            Assert.That(confirmed.GetProperty("cashBox").GetProperty("lastHolderOperationAt").ValueKind, Is.EqualTo(JsonValueKind.String));
            Assert.That(twice.GetProperty("cashBox").Amount("balance"), Is.EqualTo(192_499.50m), "double appui : une seule confirmation");
            Assert.That(twice.GetProperty("cashBox").Text("version"), Is.EqualTo(confirmed.GetProperty("cashBox").Text("version")));
        });
    }

    [Test]
    public async Task A_dispute_needs_its_reason_and_the_direction_cancels_it_with_a_note()
    {
        var box = await OpenBoxAsync(confirm: false);
        var dispute = FundingUrl(box.Id, box.FirstFundingId, "dispute");
        var cancel = FundingUrl(box.Id, box.FirstFundingId, "cancel");

        foreach (var (body, field) in new (object, string)[]
                 {
                     (new { reasonCode = (string?)null }, "reasonCode"),
                     (new { reasonCode = "Inconnu" }, "reasonCode"),
                     (new { reasonCode = "WrongAmount" }, "receivedAmount"),
                     (new { reasonCode = "WrongAmount", receivedAmount = 10.005m }, "receivedAmount"),
                     (new { reasonCode = "Other" }, "reasonNote"),
                 })
        {
            var problem = await box.Holder.PostAsync(dispute, body).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
            Assert.That(problem.ErrorFields(), Does.Contain(field));
        }

        var disputed = await box.Holder.PostAsync(dispute, new { reasonCode = "WrongAmount", receivedAmount = 150_000m, reasonNote = "Il manque une liasse" })
            .ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(dispute, new { reasonCode = "NothingReceived" }).ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(FundingUrl(box.Id, box.FirstFundingId, "confirm")).RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");
        var detail = await Direction.GetAsync(BoxUrl(box.Id)).ExpectAsync(HttpStatusCode.OK);
        await Direction.PostAsync(cancel, new { reasonNote = "  " }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var cancelled = await Direction.PostAsync(cancel, new { reasonNote = "Ressaisie à venir" }).ExpectAsync(HttpStatusCode.OK);
        await Direction.PostAsync(cancel, new { reasonNote = "Encore" }).ExpectAsync(HttpStatusCode.OK);
        var events = await Factory.DbAsync(db => db.CashEvents.AsNoTracking().Where(row => row.SubjectId == box.FirstFundingId).ToListAsync());

        Assert.Multiple(() =>
        {
            Assert.That(disputed.GetProperty("transfer").Text("status"), Is.EqualTo("Disputed"));
            Assert.That(disputed.GetProperty("transfer").GetProperty("dispute").Amount("receivedAmount"), Is.EqualTo(150_000m));
            Assert.That(disputed.GetProperty("cashBox").Amount("balance"), Is.Zero);
            Assert.That(disputed.GetProperty("cashBox").Amount("pendingFundingAmount"), Is.Zero);
            Assert.That(detail.Array("pendingTransfers").Single().Text("status"), Is.EqualTo("Disputed"), "reste à traiter par la direction");
            Assert.That(cancelled.GetProperty("transfer").Text("status"), Is.EqualTo("Cancelled"));
            Assert.That(cancelled.GetProperty("transfer").GetProperty("cancellation").Text("note"), Is.EqualTo("Ressaisie à venir"));
            Assert.That(events.OrderBy(row => row.Id).Select(row => (row.FromStatus, row.ToStatus)), Is.EqualTo(new (string?, string?)[]
            {
                (null, "AwaitingConfirmation"), ("AwaitingConfirmation", "Disputed"), ("Disputed", "Cancelled"),
            }), "qui, quand, ancien et nouveau statut ; les doubles appuis n'écrivent rien");
        });
    }

    [Test]
    public async Task A_resend_returns_the_existing_funding_before_any_state_check()
    {
        var box = await OpenBoxAsync();
        var other = await OpenBoxAsync();
        var body = FundingBody(1_000m, Today);

        var first = await Direction.PostAsync(FundingsUrl(box.Id), body).ExpectAsync(HttpStatusCode.Created);
        var elsewhere = await Direction.PostAsync(FundingsUrl(other.Id), body).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await Factory.CloseBoxDirectlyAsync(box.Id);
        var again = await Direction.PostAsync(FundingsUrl(box.Id), body).ExpectAsync(HttpStatusCode.OK);
        await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(1_000m, Today)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        var pending = first.GetProperty("transfer").Id();
        await box.Holder.PostAsync(FundingUrl(box.Id, pending, "confirm")).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        await box.Holder.PostAsync(FundingUrl(box.Id, pending, "dispute"), new { reasonCode = "NothingReceived" }).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        await Direction.PostAsync(FundingUrl(box.Id, pending, "cancel"), new { reasonNote = "x" }).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");

        Assert.Multiple(() =>
        {
            Assert.That(again.GetProperty("transfer").Id(), Is.EqualTo(pending));
            Assert.That(again.GetProperty("transfer").Text("number"), Is.EqualTo("ALM-002"));
            Assert.That(elsewhere.ErrorFields(), Is.EqualTo(new[] { "clientId" }));
        });
    }

    [Test]
    public async Task Amount_and_date_are_checked_and_a_disabled_holder_receives_nothing()
    {
        var box = await OpenBoxAsync();
        foreach (var amount in new[] { 0m, -1m, 100.005m })
        {
            await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(amount, Today)).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        }

        await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(10m, Today.AddDays(1))).RefusedAsync(HttpStatusCode.BadRequest, "DATE_INVALIDE");
        await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(10m, Today, overrides: body => body.Remove("date"))).RefusedAsync(HttpStatusCode.BadRequest, "DATE_INVALIDE");
        await Direction.PostAsync(FundingsUrl(Guid.NewGuid()), FundingBody(10m, Today)).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        var past = await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(10m, Today.AddDays(-90))).ExpectAsync(HttpStatusCode.Created);

        await Factory.SetActiveAsync(box.Holder.Account.Id, false);
        await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(10m, Today)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "TITULAIRE_DESACTIVE");
        var disabled = await ReadBoxAsync(box.Id);
        // La direction peut toujours annuler la remise que le chef ne confirmera pas.
        await Direction.PostAsync(FundingUrl(box.Id, past.GetProperty("transfer").Id(), "cancel"), new { reasonNote = "Départ" }).ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(disabled.Marks(), Does.Contain("HolderDisabled"));
            Assert.That(disabled.Amount("pendingFundingAmount"), Is.EqualTo(10m));
        });
    }

    [Test]
    public async Task Two_identical_fundings_the_same_day_are_marked_and_never_blocked()
    {
        var box = await OpenBoxAsync(7_000m);

        var second = await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(7_000m, Today)).ExpectAsync(HttpStatusCode.Created);
        var different = await Direction.PostAsync(FundingsUrl(box.Id), FundingBody(7_000m, Today.AddDays(-1))).ExpectAsync(HttpStatusCode.Created);
        var marked = (await Direction.GetAsync(LedgerUrl(box.Id)).ExpectAsync(HttpStatusCode.OK)).Array("items");
        await Direction.PostAsync(FundingUrl(box.Id, second.GetProperty("transfer").Id(), "cancel"), new { reasonNote = "En double" }).ExpectAsync(HttpStatusCode.OK);
        var cleared = (await Direction.GetAsync(LedgerUrl(box.Id)).ExpectAsync(HttpStatusCode.OK)).Array("items");

        Assert.Multiple(() =>
        {
            Assert.That(second.GetProperty("transfer").Marks(), Is.EqualTo(new[] { "PossibleDuplicate" }));
            Assert.That(different.GetProperty("transfer").Marks(), Is.Empty);
            Assert.That(marked.Where(line => line.Marks().Contains("PossibleDuplicate")).Select(line => line.Text("number")), Is.EquivalentTo(new[] { "ALM-001", "ALM-002" }));
            Assert.That(cleared.Where(line => line.Marks().Contains("PossibleDuplicate")), Is.Empty, "une alimentation annulée ne compte plus");
        });
    }
}
