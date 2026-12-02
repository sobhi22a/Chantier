using System.Globalization;
using System.Net;
using System.Text.Json;
using Chantier.Infrastructure.Persistence;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;
using static Chantier.IntegrationTests.Support.DeliveriesTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>
/// A-12, RQ-02 : <b>tout ou rien</b>. Une contrainte <c>CHECK</c> temporaire (<c>WITH NOCHECK</c>) fait echouer une ecriture <b>apres</b> les precedentes :
/// sur <c>CashEvents</c> (l'historique, au premier enregistrement) puis sur <c>CashBoxes</c> (le recalcul des totaux, au second, alors que la ligne, le numero
/// et l'historique sont deja ecrits dans la transaction). Il ne doit rien rester : ni ligne, ni historique, ni numero consomme, ni total change ; la meme
/// requete rejouee ensuite reussit avec le meme numero.
/// </summary>
[TestFixture]
public class CashAtomicityTests : CashFixtureBase
{
    private const string Constraint = "CK_Test_Atomicity";

    public enum Breaks
    {
        History,
        Totals,
    }

    /// <summary>Etat complet de la caisse en base : toute difference, meme de version, apparait.</summary>
    private Task<string> SnapshotAsync() => Factory.DbAsync(async db =>
    {
        var boxes = await db.CashBoxes.IgnoreQueryFilters().AsNoTracking().ToListAsync();
        var transfers = await db.CashTransfers.IgnoreQueryFilters().AsNoTracking().ToListAsync();
        var expenses = await db.CashExpenses.IgnoreQueryFilters().AsNoTracking().ToListAsync();
        var events = await db.CashEvents.IgnoreQueryFilters().AsNoTracking().Select(cashEvent => cashEvent.Id).ToListAsync();
        var counters = await db.SiteCounters.AsNoTracking().ToListAsync();
        var lines = boxes.Select(box => string.Create(
                CultureInfo.InvariantCulture,
                $"box {box.Id} {box.Status} {box.Balance} {box.ReceivedAmount} {box.PendingFundingAmount} {box.SpentAmount} {box.OverdraftCount} {box.LastHolderOperationAt:O} {box.Version}"))
            .Concat(transfers.Select(transfer => $"transfer {transfer.Id} {transfer.Status} {transfer.Version}"))
            .Concat(expenses.Select(expense => string.Create(
                CultureInfo.InvariantCulture, $"expense {expense.Id} {expense.Status} {expense.Amount} {expense.IsOverdraft} {expense.Version}")))
            .Concat(events.Select(id => $"event {id}"))
            .Concat(counters.Select(counter => $"counter {counter.SiteId} {counter.Prefix} {counter.LastValue}"))
            .Order(StringComparer.Ordinal);
        return string.Join('\n', lines);
    });

    /// <summary>Joue la requete avec la panne, verifie que rien n'a bouge, repare, puis la rejoue.</summary>
    private async Task<JsonElement> FailsThenSucceedsAsync(
        Breaks breaks, Guid? boxId, Func<Task<HttpResponseMessage>> call, HttpStatusCode success)
    {
        var table = breaks == Breaks.History ? "CashEvents" : "CashBoxes";
        var condition = "1 = 0";
        if (breaks == Breaks.Totals && boxId is { } id)
        {
            // Les totaux actuels restent permis : seul le recalcul, qui les change, echoue.
            var box = await Factory.BoxRowAsync(id);
            condition = string.Create(
                CultureInfo.InvariantCulture,
                $"[ReceivedAmount] = {box.ReceivedAmount} AND [PendingFundingAmount] = {box.PendingFundingAmount} AND [SpentAmount] = {box.SpentAmount}");
        }
        else if (breaks == Breaks.Totals)
        {
            // Ouverture : la caisse s'insere avec des totaux nuls, le recalcul echoue.
            condition = "[PendingFundingAmount] = 0";
        }

        var before = await SnapshotAsync();
        await ExecuteAsync($"ALTER TABLE [{table}] WITH NOCHECK ADD CONSTRAINT [{Constraint}] CHECK ({condition})");
        try
        {
            var failed = await call();
            Assert.That(failed.StatusCode, Is.EqualTo(HttpStatusCode.InternalServerError), await failed.Content.ReadAsStringAsync());
        }
        finally
        {
            await ExecuteAsync($"ALTER TABLE [{table}] DROP CONSTRAINT [{Constraint}]");
        }

        Assert.That(await SnapshotAsync(), Is.EqualTo(before), "Aucune ligne, aucun historique, aucun numéro, aucun total ne doit rester.");
        return await call().ExpectAsync(success);
    }

    private Task<int> ExecuteAsync(string sql) => Factory.DbAsync(db => db.Database.ExecuteSqlRawAsync(sql));

    [TestCase(Breaks.History)]
    [TestCase(Breaks.Totals)]
    public async Task Opening_writes_the_box_and_its_first_funding_together_or_nothing(Breaks breaks)
    {
        var chef = await NewChefAsync();
        var site = await NewSiteAsync(chef);
        var body = OpenBody(chef.Account.Id, site.Id);

        var opened = await FailsThenSucceedsAsync(breaks, null, () => Direction.PostAsync(Boxes, body), HttpStatusCode.Created);

        Assert.Multiple(() =>
        {
            Assert.That(opened.GetProperty("cashBox").Text("number"), Is.EqualTo("CAI-001"), "numéro non consommé");
            Assert.That(opened.Array("pendingTransfers").Single().Text("number"), Is.EqualTo("ALM-001"));
        });
    }

    [TestCase(Breaks.History)]
    [TestCase(Breaks.Totals)]
    public async Task A_funding_is_written_whole_or_not_at_all(Breaks breaks)
    {
        var box = await OpenBoxAsync();
        var body = FundingBody(50_000m, Today);

        var funded = await FailsThenSucceedsAsync(breaks, box.Id, () => Direction.PostAsync(FundingsUrl(box.Id), body), HttpStatusCode.Created);

        Assert.Multiple(() =>
        {
            Assert.That(funded.GetProperty("transfer").Text("number"), Is.EqualTo("ALM-002"));
            Assert.That(funded.GetProperty("cashBox").Amount("pendingFundingAmount"), Is.EqualTo(50_000m));
        });
    }

    [TestCase(Breaks.History, "confirm")]
    [TestCase(Breaks.Totals, "confirm")]
    [TestCase(Breaks.History, "dispute")]
    [TestCase(Breaks.Totals, "dispute")]
    [TestCase(Breaks.History, "cancel")]
    [TestCase(Breaks.Totals, "cancel")]
    public async Task A_funding_transition_changes_the_line_the_history_and_the_totals_together(Breaks breaks, string action)
    {
        var box = await OpenBoxAsync(confirm: false);
        var url = FundingUrl(box.Id, box.FirstFundingId, action);
        var session = action == "cancel" ? Direction : box.Holder;
        var body = new { reasonCode = "NothingReceived", reasonNote = "Erreur de saisie" };

        var result = await FailsThenSucceedsAsync(breaks, box.Id, () => session.PostAsync(url, body), HttpStatusCode.OK);

        Assert.That(result.GetProperty("cashBox").Amount("pendingFundingAmount"), Is.Zero);
    }

    [TestCase(Breaks.History)]
    [TestCase(Breaks.Totals)]
    public async Task An_expense_its_number_its_history_and_the_balance_are_written_together(Breaks breaks)
    {
        var box = await OpenBoxAsync(5_000m);
        var body = ExpenseBody(6_000m, Materials, Today);

        var created = await FailsThenSucceedsAsync(breaks, box.Id, () => box.Holder.PostAsync(ExpensesUrl(box.Id), body), HttpStatusCode.Created);

        Assert.Multiple(() =>
        {
            Assert.That(created.GetProperty("expense").Text("number"), Is.EqualTo("DEC-001"));
            Assert.That(created.Array("cashBoxes").Single().Amount("balance"), Is.EqualTo(-1_000m));
            Assert.That(created.GetProperty("expense").Marks(), Does.Contain("Overdraft"));
        });
    }

    [TestCase(Breaks.History)]
    [TestCase(Breaks.Totals)]
    public async Task A_correction_is_applied_whole_or_not_at_all(Breaks breaks)
    {
        var box = await OpenBoxAsync(10_000m);
        var expense = (await SpendAsync(box, 3_000m)).GetProperty("expense");
        var body = CorrectionBody(expense, fields => fields["amount"] = 12_000m);

        var corrected = await FailsThenSucceedsAsync(
            breaks, box.Id, () => box.Holder.PutAsync(ExpenseUrl(box.Id, expense.Id()), body), HttpStatusCode.OK);

        Assert.Multiple(() =>
        {
            Assert.That(corrected.Array("cashBoxes").Single().Amount("balance"), Is.EqualTo(-2_000m));
            Assert.That(corrected.GetProperty("expense").Marks(), Does.Contain("Overdraft"));
        });
    }

    [TestCase(Breaks.History)]
    [TestCase(Breaks.Totals)]
    public async Task A_cancellation_restores_the_balance_only_with_its_history(Breaks breaks)
    {
        var box = await OpenBoxAsync(10_000m);
        var expense = (await SpendAsync(box, 3_000m)).GetProperty("expense");
        var url = $"{ExpenseUrl(box.Id, expense.Id())}/cancel";

        var cancelled = await FailsThenSucceedsAsync(
            breaks, box.Id, () => box.Holder.PostAsync(url, new { reasonCode = "EntryError" }), HttpStatusCode.OK);

        Assert.That(cancelled.Array("cashBoxes").Single().Amount("balance"), Is.EqualTo(10_000m));
    }

    [Test]
    public async Task A_photo_whose_line_cannot_be_written_leaves_no_file_and_stays_pending()
    {
        var box = await OpenBoxAsync();
        var expense = (await SpendAsync(box, 1_000m)).GetProperty("expense");
        var jpeg = Jpeg(41);
        var photo = await box.Holder.PostAsync(ExpensePhotosUrl(box.Id, expense.Id()), new
        {
            clientId = Guid.NewGuid(),
            takenAt = "2026-11-26T08:10:00Z",
            contentType = "image/jpeg",
            sizeBytes = jpeg.Length,
            sha256 = Sha256Hex(jpeg),
        }).ExpectAsync(HttpStatusCode.Created);
        var root = Path.GetFullPath(Factory.Settings["Storage:PhotosRoot"]!);
        var files = Directory.GetFiles(root, "*", SearchOption.AllDirectories).Order().ToList();

        await FailsThenSucceedsWithFilesAsync(box, photo.Id(), jpeg, root, files);

        Assert.That(Directory.GetFiles(root, "*", SearchOption.AllDirectories), Has.Length.EqualTo(files.Count + 1), "un seul fichier, celui de l'envoi réussi");
    }

    private async Task FailsThenSucceedsWithFilesAsync(OpenedBox box, Guid photoId, byte[] jpeg, string root, List<string> files)
    {
        var before = await SnapshotAsync();
        await ExecuteAsync($"ALTER TABLE [CashEvents] WITH NOCHECK ADD CONSTRAINT [{Constraint}] CHECK (1 = 0)");
        try
        {
            var failed = await box.Holder.PutBytesAsync(PhotoContentUrl(photoId), jpeg);
            Assert.That(failed.StatusCode, Is.EqualTo(HttpStatusCode.InternalServerError));
        }
        finally
        {
            await ExecuteAsync($"ALTER TABLE [CashEvents] DROP CONSTRAINT [{Constraint}]");
        }

        Assert.Multiple(async () =>
        {
            Assert.That(await SnapshotAsync(), Is.EqualTo(before));
            Assert.That(Directory.GetFiles(root, "*", SearchOption.AllDirectories).Order(), Is.EqualTo(files), "le fichier est supprimé avec la transaction");
            Assert.That(
                await Factory.DbAsync(db => db.Photos.AsNoTracking().Where(row => row.Id == photoId).Select(row => row.StorageKey).SingleAsync()), Is.Null);
        });

        var retried = await box.Holder.PutBytesAsync(PhotoContentUrl(photoId), jpeg);
        Assert.That(retried.StatusCode, Is.EqualTo(HttpStatusCode.OK), await retried.Content.ReadAsStringAsync());
    }
}
