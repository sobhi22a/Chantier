using System.Net;
using System.Text.Json;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;
using static Chantier.IntegrationTests.Support.SyncTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>Passe 2 (ADR 0026) : pull et push des entites de caisse, titulaire et direction.</summary>
[TestFixture]
public class CashSyncTests : CashFixtureBase
{
    private static object ExpenseOperation(
        Guid clientId, Guid boxId, Guid siteId, decimal amount, Guid categoryId, DateOnly date, Action<Dictionary<string, object?>>? payload = null)
    {
        var body = new Dictionary<string, object?>
        {
            ["cashBoxId"] = boxId,
            ["amount"] = amount,
            ["date"] = Day(date),
            ["categoryId"] = categoryId,
            ["noProofReasonCode"] = "VendorWithoutReceipt",
            ["withPhoto"] = false,
        };
        payload?.Invoke(body);
        return new Dictionary<string, object?>
        {
            ["clientId"] = clientId,
            ["entity"] = "cashExpense",
            ["operation"] = "create",
            ["siteId"] = siteId,
            ["baseVersion"] = null,
            ["payload"] = body,
        };
    }

    private static object TransitionOperation(Guid opClientId, string entity, Guid siteId, Dictionary<string, object?> payload)
        => new Dictionary<string, object?>
        {
            ["clientId"] = opClientId,
            ["entity"] = entity,
            ["operation"] = "transition",
            ["siteId"] = siteId,
            ["baseVersion"] = null,
            ["payload"] = payload,
        };

    private static object UpdateOperation(Guid opClientId, string entity, Guid siteId, Dictionary<string, object?> payload)
        => new Dictionary<string, object?>
        {
            ["clientId"] = opClientId,
            ["entity"] = entity,
            ["operation"] = "update",
            ["siteId"] = siteId,
            ["baseVersion"] = null,
            ["payload"] = payload,
        };

    private static object TransferCreateOperation(Guid clientId, Guid boxId, Guid siteId, string kind, decimal amount, DateOnly date)
        => new Dictionary<string, object?>
        {
            ["clientId"] = clientId,
            ["entity"] = "cashTransfer",
            ["operation"] = "create",
            ["siteId"] = siteId,
            ["baseVersion"] = null,
            ["payload"] = new Dictionary<string, object?> { ["cashBoxId"] = boxId, ["kind"] = kind, ["amount"] = amount, ["date"] = Day(date), ["paymentMode"] = "Cash" },
        };

    [Test]
    public async Task The_holder_receives_full_boxes_their_own_transfers_expenses_and_the_people_of_their_sites()
    {
        var box = await OpenBoxAsync(100_000m);
        var person = await NewPersonAsync(box.Holder, box.Site.Id, "Rachid Pull");
        var spent = await SpendAsync(box, 1_000m);

        var (changes, _, _) = await box.Holder.PullAllAsync();

        Assert.Multiple(() =>
        {
            Assert.That(changes.Of("cashCategory"), Is.Not.Empty);
            var sitePerson = changes.Of("sitePerson").Select(row => row.GetProperty("data")).Single(data => data.GetProperty("tierId").GetGuid() == person);
            Assert.That(sitePerson.GetProperty("fullName").GetString(), Is.EqualTo("Rachid Pull"));
            Assert.That(sitePerson.GetProperty("isActive").GetBoolean(), Is.True);

            var boxRow = changes.Of("cashBox").Select(row => row.GetProperty("data")).Single(data => data.GetProperty("id").GetGuid() == box.Id);
            Assert.That(boxRow.GetProperty("balance").GetDecimal(), Is.EqualTo(99_000m), "forme complète : le solde est présent");

            var transferRow = changes.Of("cashTransfer").Select(row => row.GetProperty("data")).Single(data => data.GetProperty("id").GetGuid() == box.FirstFundingId);
            Assert.That(transferRow.GetProperty("status").GetString(), Is.EqualTo("Confirmed"));

            var expenseRow = changes.Of("cashExpense").Select(row => row.GetProperty("data")).Single(data => data.GetProperty("id").GetGuid() == spent.GetProperty("expense").Id());
            Assert.That(expenseRow.GetProperty("marks").EnumerateArray().Select(mark => mark.GetString()), Does.Not.Contain("PossibleDuplicate"));
        });
    }

    [Test]
    public async Task The_direction_receives_reduced_open_boxes_and_only_fundings_never_an_expense_or_a_category()
    {
        var box = await OpenBoxAsync(100_000m);
        await SpendAsync(box, 1_000m);
        await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(500m, Today)).ExpectAsync(HttpStatusCode.Created);

        var (changes, _, _) = await Direction.PullAllAsync();

        Assert.Multiple(() =>
        {
            var boxRow = changes.Of("cashBox").Select(row => row.GetProperty("data")).Single(data => data.GetProperty("id").GetGuid() == box.Id);
            Assert.That(boxRow.TryGetProperty("balance", out _), Is.False, "aucun montant pour la direction");
            Assert.That(boxRow.GetProperty("holderName").GetString(), Is.EqualTo(box.Holder.Account.FullName));

            var transferRows = changes.Of("cashTransfer").Where(row => row.GetProperty("siteId").GetGuid() == box.Site.Id).ToList();
            Assert.That(transferRows, Has.Exactly(1).Items, "seulement l'alimentation, jamais la restitution");
            Assert.That(transferRows[0].GetProperty("data").GetProperty("kind").GetString(), Is.EqualTo("Funding"));

            Assert.That(changes.Of("cashExpense"), Is.Empty);
            Assert.That(changes.Of("cashCategory"), Is.Empty);
            Assert.That(changes.Of("sitePerson"), Is.Empty);
            Assert.That(changes.Of("cashPhoto"), Is.Empty);
        });
    }

    private static string ReturnsUrl(Guid boxId) => $"{BoxUrl(boxId)}/returns";

    [Test]
    public async Task Closing_a_box_tombstones_it_for_the_direction_but_the_holder_keeps_seeing_it_closed()
    {
        var box = await OpenBoxAsync(1_000m);
        await box.Holder.PostAsync(ReturnsUrl(box.Id), FundingBody(1_000m, Today)).ExpectAsync(HttpStatusCode.Created);
        var detail = await Direction.GetAsync(BoxUrl(box.Id)).ExpectAsync(HttpStatusCode.OK);
        await Direction.PostAsync($"{ReturnsUrl(box.Id)}/{detail.Array("pendingTransfers")[0].Id()}/confirm").ExpectAsync(HttpStatusCode.OK);

        var (directionCursorChanges, _, directionCursor) = await Direction.PullAllAsync();
        Assert.That(directionCursorChanges.Of("cashBox").Select(row => row.GetProperty("data").GetProperty("id").GetGuid()), Does.Contain(box.Id));
        var (holderCursorChanges, _, holderCursor) = await box.Holder.PullAllAsync();
        Assert.That(holderCursorChanges.Of("cashBox").Select(row => row.GetProperty("data").GetProperty("id").GetGuid()), Does.Contain(box.Id));

        await Direction.PostAsync($"{BoxUrl(box.Id)}/close").ExpectAsync(HttpStatusCode.OK);

        var (_, directionDeleted, _) = await Direction.PullAllAsync(directionCursor);
        var (holderChanges, holderDeleted, _) = await box.Holder.PullAllAsync(holderCursor);

        Assert.Multiple(() =>
        {
            Assert.That(directionDeleted.Where(row => row.GetProperty("entity").GetString() == "cashBox").Select(row => row.GetProperty("id").GetGuid()), Does.Contain(box.Id));
            Assert.That(holderDeleted.Of("cashBox"), Is.Empty, "le titulaire garde sa caisse, même clôturée");
            Assert.That(holderChanges.Of("cashBox").Single(row => row.GetProperty("id").GetGuid() == box.Id).GetProperty("data").GetProperty("status").GetString(), Is.EqualTo("Closed"));
        });
    }

    [Test]
    public async Task Renaming_a_tier_touches_its_assignments_so_the_holder_sees_the_new_name()
    {
        var box = await OpenBoxAsync();
        var person = await NewPersonAsync(box.Holder, box.Site.Id, "Avant Renommage");
        var (_, _, cursor) = await box.Holder.PullAllAsync();

        var tier = await Admin.GetAsync($"/api/v1/tiers/{person}").ExpectAsync(HttpStatusCode.OK);
        await Admin.PutAsync(
            $"/api/v1/tiers/{person}",
            new { version = tier.GetProperty("version").GetString(), fullName = "Après Renommage", tradeIds = tier.Array("trades").Select(trade => trade.GetProperty("tradeId").GetGuid()) })
            .ExpectAsync(HttpStatusCode.OK);

        var (changes, _, _) = await box.Holder.PullAllAsync(cursor);
        var sitePerson = changes.Of("sitePerson").Single(row => row.GetProperty("data").GetProperty("tierId").GetGuid() == person);
        Assert.That(sitePerson.GetProperty("data").GetProperty("fullName").GetString(), Is.EqualTo("Après Renommage"));
    }

    [Test]
    public async Task Pushing_an_expense_is_idempotent_and_a_correction_merges_with_a_three_value_compare()
    {
        var box = await OpenBoxAsync(100_000m);
        var createClientId = Guid.NewGuid();
        var created = await box.Holder.PushAsync(ExpenseOperation(createClientId, box.Id, box.Site.Id, 5_000m, Materials, Today));
        var resent = await box.Holder.PushAsync(ExpenseOperation(createClientId, box.Id, box.Site.Id, 5_000m, Materials, Today));
        var expenseId = created[0].GetProperty("resource").GetProperty("expense").Id();

        var opClientId = Guid.NewGuid();
        var good = await box.Holder.PushAsync(UpdateOperation(
            opClientId, "cashExpense", box.Site.Id,
            new Dictionary<string, object?>
            {
                ["cashBoxId"] = box.Id,
                ["expenseId"] = expenseId,
                ["changes"] = new Dictionary<string, object?> { ["amount"] = 5_500m },
                ["base"] = new Dictionary<string, object?> { ["amount"] = 5_000m },
            }));
        var replay = await box.Holder.PushAsync(UpdateOperation(
            opClientId, "cashExpense", box.Site.Id,
            new Dictionary<string, object?>
            {
                ["cashBoxId"] = box.Id,
                ["expenseId"] = expenseId,
                ["changes"] = new Dictionary<string, object?> { ["amount"] = 5_500m },
                ["base"] = new Dictionary<string, object?> { ["amount"] = 5_000m },
            }));

        var staleBaseClientId = Guid.NewGuid();
        var conflict = await box.Holder.PushAsync(UpdateOperation(
            staleBaseClientId, "cashExpense", box.Site.Id,
            new Dictionary<string, object?>
            {
                ["cashBoxId"] = box.Id,
                ["expenseId"] = expenseId,
                ["changes"] = new Dictionary<string, object?> { ["amount"] = 6_000m },
                ["base"] = new Dictionary<string, object?> { ["amount"] = 5_000m },
            }));

        Assert.Multiple(() =>
        {
            Assert.That(created[0].Status(), Is.EqualTo("applied"));
            Assert.That(resent[0].Status(), Is.EqualTo("duplicate"));
            Assert.That(good[0].Status(), Is.EqualTo("applied"));
            Assert.That(good[0].GetProperty("resource").GetProperty("expense").Amount("amount"), Is.EqualTo(5_500m));
            Assert.That(good[0].GetProperty("resource").GetProperty("cashBoxes")[0].Amount("balance"), Is.EqualTo(94_500m));
            Assert.That(replay[0].Status(), Is.EqualTo("duplicate"), "renvoi du même clientId d'opération : rien n'est rejoué");
            Assert.That(conflict[0].Status(), Is.EqualTo("conflict"));
            Assert.That(conflict[0].Code(), Is.EqualTo("CONFLIT_VERSION"));
            Assert.That(conflict[0].GetProperty("current").GetProperty("expense").Amount("amount"), Is.EqualTo(5_500m), "la valeur de départ n'est plus la bonne");
        });
    }

    [Test]
    public async Task Pushing_cancel_resubmit_and_move_follow_the_same_transition_contract()
    {
        var box = await OpenBoxAsync(100_000m);
        var other = await OpenBoxAsync(50_000m, holder: box.Holder);

        var cancelExpense = await SpendAsync(box, 1_000m);
        var cancel = await box.Holder.PushAsync(TransitionOperation(
            Guid.NewGuid(), "cashExpense", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["expenseId"] = cancelExpense.GetProperty("expense").Id(), ["action"] = "cancel", ["reasonCode"] = "EntryError" }));

        var resubmitExpense = await SpendAsync(box, 2_000m);
        var resubmitId = resubmitExpense.GetProperty("expense").Id();
        await Direction.PostAsync(
            $"{ExpenseUrl(box.Id, resubmitId)}/request-info",
            new { version = resubmitExpense.GetProperty("expense").Text("version"), reasonNote = "Précisez le fournisseur" }).ExpectAsync(HttpStatusCode.OK);
        var resubmit = await box.Holder.PushAsync(TransitionOperation(
            Guid.NewGuid(), "cashExpense", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["expenseId"] = resubmitId, ["action"] = "resubmit", ["reply"] = "Fournisseur ajouté" }));

        var moveExpense = await SpendAsync(box, 3_000m);
        var moveId = moveExpense.GetProperty("expense").Id();
        var moveOpClientId = Guid.NewGuid();
        var newExpenseClientId = Guid.NewGuid();
        var move = await box.Holder.PushAsync(TransitionOperation(
            moveOpClientId, "cashExpense", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["expenseId"] = moveId, ["action"] = "move", ["targetCashBoxId"] = other.Id, ["newExpenseClientId"] = newExpenseClientId }));
        var moveReplay = await box.Holder.PushAsync(TransitionOperation(
            moveOpClientId, "cashExpense", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["expenseId"] = moveId, ["action"] = "move", ["targetCashBoxId"] = other.Id, ["newExpenseClientId"] = newExpenseClientId }));

        Assert.Multiple(() =>
        {
            Assert.That(cancel[0].Status(), Is.EqualTo("applied"));
            Assert.That(cancel[0].GetProperty("resource").GetProperty("expense").Text("status"), Is.EqualTo("Cancelled"));
            Assert.That(resubmit[0].Status(), Is.EqualTo("applied"));
            Assert.That(resubmit[0].GetProperty("resource").GetProperty("expense").Text("status"), Is.EqualTo("Submitted"));
            Assert.That(move[0].Status(), Is.EqualTo("applied"));
            var moveResource = move[0].GetProperty("resource");
            Assert.That(moveResource.GetProperty("expense").Text("cashBoxId"), Is.EqualTo(other.Id.ToString()));
            Assert.That(moveResource.GetProperty("previousExpense").Text("status"), Is.EqualTo("Cancelled"));
            Assert.That(moveResource.GetProperty("cashBoxes").EnumerateArray(), Has.Exactly(2).Items);
            Assert.That(moveReplay[0].Status(), Is.EqualTo("duplicate"));
            Assert.That(moveReplay[0].GetProperty("resource").GetProperty("expense").Text("cashBoxId"), Is.EqualTo(other.Id.ToString()), "le renvoi redonne la même nouvelle dépense");
        });
    }

    [Test]
    public async Task A_direction_funding_is_created_in_reduced_form_and_a_holder_return_in_full_form()
    {
        var box = await OpenBoxAsync(100_000m);

        var funding = await Direction.PushAsync(TransferCreateOperation(Guid.NewGuid(), box.Id, box.Site.Id, "Funding", 20_000m, Today));
        var ret = await box.Holder.PushAsync(TransferCreateOperation(Guid.NewGuid(), box.Id, box.Site.Id, "Return", 10_000m, Today));

        Assert.Multiple(() =>
        {
            Assert.That(funding[0].Status(), Is.EqualTo("applied"));
            Assert.That(funding[0].GetProperty("resource").GetProperty("transfer").Text("kind"), Is.EqualTo("Funding"));
            Assert.That(funding[0].GetProperty("resource").GetProperty("cashBoxes")[0].TryGetProperty("balance", out _), Is.False, "la direction ne reçoit aucun montant");
            Assert.That(ret[0].Status(), Is.EqualTo("applied"));
            Assert.That(ret[0].GetProperty("resource").GetProperty("cashBoxes")[0].Amount("balance"), Is.EqualTo(100_000m), "le disponible baisse, pas encore le solde");
        });
    }

    [Test]
    public async Task A_funding_is_confirmed_by_push_and_a_wrong_action_for_the_kind_is_rejected()
    {
        var box = await OpenBoxAsync(confirm: false);

        var confirm = await box.Holder.PushAsync(TransitionOperation(
            Guid.NewGuid(), "cashTransfer", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["transferId"] = box.FirstFundingId, ["action"] = "confirm" }));

        var returned = await box.Holder.PushAsync(TransferCreateOperation(Guid.NewGuid(), box.Id, box.Site.Id, "Return", 1_000m, Today));
        var returnId = returned[0].GetProperty("resource").GetProperty("transfer").Id();
        var wrongAction = await box.Holder.PushAsync(TransitionOperation(
            Guid.NewGuid(), "cashTransfer", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["transferId"] = returnId, ["action"] = "confirm" }));

        Assert.Multiple(() =>
        {
            Assert.That(confirm[0].Status(), Is.EqualTo("applied"));
            Assert.That(confirm[0].GetProperty("resource").GetProperty("transfer").Text("status"), Is.EqualTo("Confirmed"));
            Assert.That(wrongAction[0].Status(), Is.EqualTo("rejected"));
            Assert.That(wrongAction[0].Code(), Is.EqualTo("ENTITE_NON_SYNCHRONISABLE"));
        });
    }

    [Test]
    public async Task A_photo_is_created_and_removed_by_push_idempotently()
    {
        var box = await OpenBoxAsync();
        // Un motif est aussi donné : sinon retirer l'unique photo serait refusé (JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE), hors du sujet de ce test.
        var spent = await SpendAsync(box, 1_000m, body =>
        {
            body["noProofReasonCode"] = "VendorWithoutReceipt";
            body["withPhoto"] = true;
        });
        var expenseId = spent.GetProperty("expense").Id();
        var jpeg = new byte[] { 0xFF, 0xD8, 0xFF, 0xD9, 1, 2, 3, 4 };
        var photoClientId = Guid.NewGuid();

        var created = await box.Holder.PushAsync(new Dictionary<string, object?>
        {
            ["clientId"] = photoClientId,
            ["entity"] = "cashPhoto",
            ["operation"] = "create",
            ["siteId"] = box.Site.Id,
            ["baseVersion"] = null,
            ["payload"] = new Dictionary<string, object?>
            {
                ["cashBoxId"] = box.Id,
                ["expenseId"] = expenseId,
                ["takenAt"] = "2026-11-26T08:10:00Z",
                ["contentType"] = "image/jpeg",
                ["sizeBytes"] = jpeg.Length,
                ["sha256"] = Convert.ToHexStringLower(System.Security.Cryptography.SHA256.HashData(jpeg)),
            },
        });

        var removeClientId = Guid.NewGuid();
        var removed = await box.Holder.PushAsync(TransitionOperation(
            removeClientId, "cashPhoto", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["photoClientId"] = photoClientId, ["action"] = "remove" }));
        var removedAgain = await box.Holder.PushAsync(TransitionOperation(
            removeClientId, "cashPhoto", box.Site.Id,
            new Dictionary<string, object?> { ["cashBoxId"] = box.Id, ["photoClientId"] = photoClientId, ["action"] = "remove" }));

        Assert.Multiple(() =>
        {
            Assert.That(created[0].Status(), Is.EqualTo("applied"));
            Assert.That(removed[0].Status(), Is.EqualTo("applied"));
            Assert.That(removedAgain[0].Status(), Is.EqualTo("duplicate"));
        });
    }

    [Test]
    public async Task A_mismatched_site_id_is_refused_without_revealing_the_box()
    {
        var box = await OpenBoxAsync();
        var otherSite = await NewSiteAsync();

        var result = await box.Holder.PushAsync(ExpenseOperation(Guid.NewGuid(), box.Id, otherSite.Id, 1_000m, Materials, Today));

        Assert.Multiple(() =>
        {
            Assert.That(result[0].Status(), Is.EqualTo("rejected"));
            Assert.That(result[0].Code(), Is.EqualTo("INTROUVABLE"));
        });
    }
}
