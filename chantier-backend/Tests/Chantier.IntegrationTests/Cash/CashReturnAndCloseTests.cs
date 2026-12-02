using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Cash;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>US-CAI-010 et US-CAI-013 : restitution au disponible, confirmation par la direction, restitution constatee, cloture avec ses blocages.</summary>
[TestFixture]
public class CashReturnAndCloseTests : CashFixtureBase
{
    private static string ReturnsUrl(Guid boxId) => $"{BoxUrl(boxId)}/returns";

    private static string ReturnUrl(Guid boxId, Guid returnId, string action) => $"{ReturnsUrl(boxId)}/{returnId}/{action}";

    private static JsonElement Box(JsonElement result) => result.GetProperty("cashBox");

    [Test]
    public async Task A_return_reduces_the_available_at_once_and_the_balance_when_the_direction_confirms()
    {
        var box = await OpenBoxAsync(200_000m);
        await SpendAsync(box, 45_000m);
        var clientId = Guid.NewGuid();

        // Disponible : 155 000. On ne rend jamais plus.
        await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(160_000m, Today))
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "MONTANT_SUPERIEUR_AU_DISPONIBLE");
        var returned = await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(100_000m, Today, clientId)).ExpectAsync(HttpStatusCode.Created);
        var resent = await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(100_000m, Today, clientId)).ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(60_000m, Today))
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "MONTANT_SUPERIEUR_AU_DISPONIBLE");
        var returnId = returned.GetProperty("transfer").Id();

        await box.Holder.PostAsync(ReturnUrl(box.Id, returnId, "confirm")).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        var confirmed = await Direction.PostAsync(ReturnUrl(box.Id, returnId, "confirm")).ExpectAsync(HttpStatusCode.OK);
        var twice = await Direction.PostAsync(ReturnUrl(box.Id, returnId, "confirm")).ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(ReturnUrl(box.Id, returnId, "cancel"), new { reasonNote = "Trop tard" })
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");

        Assert.Multiple(() =>
        {
            Assert.That(returned.GetProperty("transfer").Text("number"), Is.EqualTo("RET-001"));
            Assert.That(returned.GetProperty("transfer").Text("status"), Is.EqualTo("AwaitingConfirmation"));
            Assert.That(Box(returned).Amount("balance"), Is.EqualTo(155_000m), "le solde ne bouge pas avant la confirmation");
            Assert.That(Box(returned).Amount("available"), Is.EqualTo(55_000m));
            Assert.That(Box(returned).Amount("pendingReturnAmount"), Is.EqualTo(100_000m));
            Assert.That(resent.GetProperty("transfer").Id(), Is.EqualTo(returnId), "même clientId : même restitution");
            Assert.That(Box(confirmed).Amount("balance"), Is.EqualTo(55_000m));
            Assert.That(Box(confirmed).Amount("returnedAmount"), Is.EqualTo(100_000m));
            Assert.That(Box(confirmed).Amount("pendingReturnAmount"), Is.Zero);
            Assert.That(confirmed.GetProperty("transfer").Text("confirmedByName"), Is.EqualTo(Direction.Account.FullName));
            Assert.That(twice.GetProperty("transfer").Text("version"), Is.EqualTo(confirmed.GetProperty("transfer").Text("version")));
        });
    }

    [Test]
    public async Task A_disputed_return_gives_the_available_back_and_each_side_cancels_what_it_may()
    {
        var box = await OpenBoxAsync(100_000m);
        var returned = await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(10_000m, Today)).ExpectAsync(HttpStatusCode.Created);
        var returnId = returned.GetProperty("transfer").Id();

        // La direction n'annule pas une restitution encore a confirmer ; elle la conteste d'abord, avec une remarque.
        await Direction.PostAsync(ReturnUrl(box.Id, returnId, "cancel"), new { reasonNote = "Non" }).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await Direction.PostAsync(ReturnUrl(box.Id, returnId, "dispute"), new { reasonNote = " " }).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var disputed = await Direction.PostAsync(ReturnUrl(box.Id, returnId, "dispute"), new { reasonNote = "Rien reçu" }).ExpectAsync(HttpStatusCode.OK);
        var cancelled = await Direction.PostAsync(ReturnUrl(box.Id, returnId, "cancel"), new { reasonNote = "Erreur de saisie" }).ExpectAsync(HttpStatusCode.OK);
        await Direction.PostAsync(ReturnUrl(box.Id, returnId, "cancel"), new { reasonNote = "Encore" }).ExpectAsync(HttpStatusCode.OK);

        var other = await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(5_000m, Today)).ExpectAsync(HttpStatusCode.Created);
        await box.Holder.PostAsync(ReturnUrl(box.Id, other.GetProperty("transfer").Id(), "cancel"), new { reasonNote = " " })
            .RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var ownCancel = await box.Holder.PostAsync(ReturnUrl(box.Id, other.GetProperty("transfer").Id(), "cancel"), new { reasonNote = "Je garde l'argent" })
            .ExpectAsync(HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(Box(returned).Amount("available"), Is.EqualTo(90_000m));
            Assert.That(disputed.GetProperty("transfer").Text("status"), Is.EqualTo("Disputed"));
            Assert.That(Box(disputed).Amount("available"), Is.EqualTo(100_000m), "contestée : le disponible est rétabli");
            Assert.That(cancelled.GetProperty("transfer").Text("status"), Is.EqualTo("Cancelled"));
            Assert.That(ownCancel.GetProperty("transfer").Text("status"), Is.EqualTo("Cancelled"));
            Assert.That(Box(ownCancel).Amount("available"), Is.EqualTo(100_000m));
        });
    }

    [Test]
    public async Task The_direction_can_record_a_return_it_saw_and_it_is_confirmed_with_a_note()
    {
        var box = await OpenBoxAsync(100_000m);
        var body = FundingBody(30_000m, Today, overrides: item => item["reasonNote"] = "Chef en déplacement");

        await box.Holder.PostAsync(ReturnsUrl(box.Id) + "/observed", body).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        var noNote = await Direction.PostAsync(ReturnsUrl(box.Id) + "/observed", FundingBody(30_000m, Today)).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        await Direction.PostAsync(ReturnsUrl(box.Id) + "/observed", FundingBody(130_000m, Today, overrides: item => item["reasonNote"] = "Trop"))
            .RefusedAsync(HttpStatusCode.UnprocessableEntity, "MONTANT_SUPERIEUR_AU_DISPONIBLE");
        var seen = await Direction.PostAsync(ReturnsUrl(box.Id) + "/observed", body).ExpectAsync(HttpStatusCode.Created);

        Assert.Multiple(() =>
        {
            Assert.That(noNote.ErrorFields(), Does.Contain("reasonNote"));
            Assert.That(seen.GetProperty("transfer").Text("status"), Is.EqualTo("Confirmed"));
            Assert.That(seen.GetProperty("transfer").GetProperty("observedByDirection").GetBoolean(), Is.True);
            Assert.That(seen.GetProperty("transfer").Text("note"), Is.EqualTo("Chef en déplacement"));
            Assert.That(Box(seen).Amount("balance"), Is.EqualTo(70_000m));
        });
    }

    [Test]
    public async Task A_box_closes_only_when_everything_is_settled_and_then_it_is_read_only()
    {
        var box = await OpenBoxAsync(confirm: false);
        var url = $"{BoxUrl(box.Id)}/close";

        var pending = await Direction.PostAsync(url).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CLOTURE_IMPOSSIBLE");
        await box.Holder.PostAsync(FundingUrl(box.Id, box.FirstFundingId, "confirm")).ExpectAsync(HttpStatusCode.OK);
        var spent = await SpendAsync(box, 5_000m);
        var money = await Direction.PostAsync(url).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CLOTURE_IMPOSSIBLE");
        await box.Holder.PostAsync(url).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");

        await Direction.PostAsync($"{ExpenseUrl(box.Id, spent.GetProperty("expense").Id())}/approve", new { version = spent.GetProperty("expense").Text("version") })
            .ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(195_000m, Today)).ExpectAsync(HttpStatusCode.Created);
        var toConfirm = await Direction.PostAsync(url).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CLOTURE_IMPOSSIBLE");
        var detail = await Direction.GetAsync(BoxUrl(box.Id)).ExpectAsync(HttpStatusCode.OK);
        var returnId = detail.Array("pendingTransfers").Single().Id();
        await Direction.PostAsync(ReturnUrl(box.Id, returnId, "confirm")).ExpectAsync(HttpStatusCode.OK);

        var closed = await Direction.PostAsync(url).ExpectAsync(HttpStatusCode.OK);
        var twice = await Direction.PostAsync(url).ExpectAsync(HttpStatusCode.OK);
        await box.Holder.PostAsync(ExpensesUrl(box.Id), ExpenseBody(100m, Materials, Today)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(1m, Today)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        var reopened = await Direction.PostAsync(Boxes, OpenBody(box.Holder.Account.Id, box.Site.Id, 10_000m)).ExpectAsync(HttpStatusCode.Created);

        Assert.Multiple(() =>
        {
            Assert.That(pending.GetProperty("errors").GetProperty("pendingTransfers").EnumerateArray().Select(item => item.GetString()), Is.EqualTo(new[] { "ALM-001" }));
            Assert.That(money.GetProperty("errors").GetProperty("balance")[0].GetString(), Is.EqualTo("195000.00"));
            Assert.That(money.GetProperty("errors").GetProperty("expensesToControl")[0].GetString(), Is.EqualTo("DEC-001"));
            Assert.That(toConfirm.GetProperty("errors").GetProperty("pendingTransfers")[0].GetString(), Is.EqualTo("RET-001"));
            Assert.That(closed.Text("status"), Is.EqualTo("Closed"));
            Assert.That(closed.Text("closedByName"), Is.EqualTo(Direction.Account.FullName));
            Assert.That(closed.Amount("balance"), Is.Zero);
            Assert.That(twice.Text("version"), Is.EqualTo(closed.Text("version")), "double appui : une seule clôture");
            Assert.That(reopened.GetProperty("cashBox").Text("number"), Is.EqualTo("CAI-002"), "une nouvelle caisse peut s'ouvrir pour le même couple");
        });
    }
}
