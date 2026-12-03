using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Entities.Identity;
using Chantier.Core.Identity;
using Chantier.Infrastructure.Storage;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using static Chantier.IntegrationTests.Support.CashTestKit;
using static Chantier.IntegrationTests.Support.DeliveriesTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>
/// RQ-03, RQ-05, RQ-10 et US-CAI-004 : justificatifs de depense. Jamais visibles par les routes ni la synchronisation des photos de bon, jamais expires par
/// la maintenance, lus seulement par qui voit la caisse.
/// </summary>
[TestFixture]
public class CashPhotoAccessTests : CashFixtureBase
{
    private static object Metadata(byte[] jpeg, Guid? clientId = null, string contentType = "image/jpeg", long? size = null, string? sha = null) => new
    {
        clientId = clientId ?? Guid.NewGuid(),
        takenAt = "2026-11-26T08:10:00Z",
        contentType,
        sizeBytes = size ?? jpeg.Length,
        sha256 = sha ?? Sha256Hex(jpeg),
    };

    private async Task<(OpenedBox Box, Guid Expense)> NewExpenseAsync(string? noProof = null, OpenedBox? box = null)
    {
        box ??= await OpenBoxAsync();
        var created = await SpendAsync(box, 1_000m, body =>
        {
            body["noProofReasonCode"] = noProof;
            body["withPhoto"] = true;
        });
        return (box, created.GetProperty("expense").Id());
    }

    private static async Task<JsonElement> AddPhotoAsync(OpenedBox box, Guid expense, byte[] jpeg, bool upload = true)
    {
        var photo = await box.Holder.PostAsync(ExpensePhotosUrl(box.Id, expense), Metadata(jpeg)).ExpectAsync(HttpStatusCode.Created);
        if (upload)
        {
            await UploadAsync(box.Holder, photo.Id(), jpeg).ExpectAsync(HttpStatusCode.OK);
        }

        return photo;
    }

    private static Task<HttpResponseMessage> UploadAsync(ApiSession session, Guid photoId, byte[] jpeg, string type = "image/jpeg")
        => session.PutBytesAsync(PhotoContentUrl(photoId), jpeg, type);

    [Test]
    public async Task A_receipt_is_declared_then_uploaded_once_stripped_of_its_location_and_read_back()
    {
        var (box, expense) = await NewExpenseAsync();
        var jpeg = Jpeg(7);
        var clientId = Guid.NewGuid();

        var created = await box.Holder.PostAsync(ExpensePhotosUrl(box.Id, expense), Metadata(jpeg, clientId)).ExpectAsync(HttpStatusCode.Created);
        var resent = await box.Holder.PostAsync(ExpensePhotosUrl(box.Id, expense), Metadata(jpeg, clientId)).ExpectAsync(HttpStatusCode.OK);
        var pending = await ReadExpenseAsync(box, expense);
        await box.Holder.GetAsync(PhotoContentUrl(created.Id())).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        var uploaded = await UploadAsync(box.Holder, created.Id(), jpeg).ExpectAsync(HttpStatusCode.OK);
        var again = await UploadAsync(box.Holder, created.Id(), jpeg).ExpectAsync(HttpStatusCode.OK);
        await UploadAsync(box.Holder, created.Id(), Jpeg(8)).RefusedAsync(HttpStatusCode.Conflict, "PHOTO_DEJA_ENVOYEE");
        var received = await ReadExpenseAsync(box, expense);
        var file = await box.Holder.GetAsync(PhotoContentUrl(created.Id()));
        var bytes = await file.Content.ReadAsByteArrayAsync();
        var revalidated = await box.Holder.GetAsync(PhotoContentUrl(created.Id()), "If-None-Match", file.Headers.ETag!.Tag);
        var byDirection = await Direction.GetAsync(PhotoContentUrl(created.Id()));

        Assert.Multiple(() =>
        {
            Assert.That(created.Text("contentStatus"), Is.EqualTo("Pending"));
            Assert.That(created.GetProperty("expenseId").GetGuid(), Is.EqualTo(expense));
            Assert.That(created.GetRawText(), Does.Not.Contain("sha256").IgnoreCase.And.Not.Contain("storageKey").IgnoreCase.And.Not.Contain("deliveryId"));
            Assert.That(resent.Id(), Is.EqualTo(created.Id()));
            Assert.That(pending.Marks(), Does.Contain("PhotoPending"));
            Assert.That(pending.GetProperty("pendingPhotoCount").GetInt32(), Is.EqualTo(1));
            Assert.That(uploaded.Text("contentStatus"), Is.EqualTo("Uploaded"));
            Assert.That(again.Text("version"), Is.EqualTo(uploaded.Text("version")), "renvoi sans effet");
            Assert.That(received.Marks(), Does.Not.Contain("PhotoPending"));
            Assert.That(received.GetProperty("photoCount").GetInt32(), Is.EqualTo(1));
            Assert.That(received.Array("photos"), Has.Length.EqualTo(1));
            Assert.That(received.Array("history").Select(item => item.Text("type")), Is.EqualTo(new[] { "Created", "PhotoAdded" }), "ajout daté et signé, une seule fois");
            Assert.That(file.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(file.Content.Headers.ContentType!.MediaType, Is.EqualTo("image/jpeg"));
            Assert.That(file.Headers.CacheControl!.ToString(), Is.EqualTo("no-cache, private"));
            Assert.That(file.Headers.GetValues("X-Content-Type-Options"), Is.EqualTo(new[] { "nosniff" }));
            Assert.That(bytes.Contains("GPSLatitude"), Is.False, "EXIF retiré");
            Assert.That(revalidated.StatusCode, Is.EqualTo(HttpStatusCode.NotModified));
            Assert.That(byDirection.StatusCode, Is.EqualTo(HttpStatusCode.OK));
        });
    }

    [Test]
    public async Task The_files_are_checked_like_delivery_notes_and_five_photos_at_most()
    {
        var (box, expense) = await NewExpenseAsync();
        var url = ExpensePhotosUrl(box.Id, expense);
        var jpeg = Jpeg(9);

        await box.Holder.PostAsync(url, Metadata(jpeg, contentType: "image/png")).RefusedAsync(HttpStatusCode.UnsupportedMediaType, "TYPE_FICHIER_REFUSE");
        await box.Holder.PostAsync(url, Metadata(jpeg, size: 6 * 1024 * 1024)).RefusedAsync(HttpStatusCode.RequestEntityTooLarge, "FICHIER_TROP_GROS");
        await box.Holder.PostAsync(url, Metadata(jpeg, sha: "abc")).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var text = "pas une image"u8.ToArray();
        var fake = await AddPhotoAsync(box, expense, text, upload: false);
        await UploadAsync(box.Holder, fake.Id(), text).RefusedAsync(HttpStatusCode.UnsupportedMediaType, "TYPE_FICHIER_REFUSE");
        var wrongHash = await AddPhotoAsync(box, expense, jpeg, upload: false);
        await UploadAsync(box.Holder, wrongHash.Id(), Jpeg(10)).RefusedAsync(HttpStatusCode.UnprocessableEntity, "TYPE_FICHIER_REFUSE");
        for (var seed = 11; seed < 14; seed++)
        {
            await AddPhotoAsync(box, expense, Jpeg((byte)seed), upload: false);
        }

        await box.Holder.PostAsync(url, Metadata(Jpeg(20))).RefusedAsync(HttpStatusCode.UnprocessableEntity, "PHOTOS_TROP_NOMBREUSES");
        Assert.That((await box.Holder.DeleteAsync($"{url}/{fake.Id()}")).StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        await box.Holder.PostAsync(url, Metadata(Jpeg(20))).ExpectAsync(HttpStatusCode.Created);
    }

    [Test]
    public async Task Removing_a_receipt_is_idempotent_never_leaves_an_expense_without_proof_and_stops_after_control()
    {
        var (box, expense) = await NewExpenseAsync();
        var url = ExpensePhotosUrl(box.Id, expense);
        var jpeg = Jpeg(21);
        var firstClient = Guid.NewGuid();
        var first = await box.Holder.PostAsync(url, Metadata(jpeg, firstClient)).ExpectAsync(HttpStatusCode.Created);
        await UploadAsync(box.Holder, first.Id(), jpeg).ExpectAsync(HttpStatusCode.OK);

        await box.Holder.DeleteAsync($"{url}/{first.Id()}").RefusedAsync(HttpStatusCode.UnprocessableEntity, "JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE");
        var second = await AddPhotoAsync(box, expense, Jpeg(22));
        var removed = await box.Holder.DeleteAsync($"{url}/{first.Id()}");
        var twice = await box.Holder.DeleteAsync($"{url}/{first.Id()}");
        await box.Holder.GetAsync(PhotoContentUrl(first.Id())).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await UploadAsync(box.Holder, first.Id(), jpeg).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await box.Holder.PostAsync(url, Metadata(jpeg, firstClient)).RefusedAsync(HttpStatusCode.BadRequest, "VALIDATION");
        var read = await ReadExpenseAsync(box, expense);
        var kept = await Factory.DbAsync(db => db.Photos.IgnoreQueryFilters().AsNoTracking().SingleAsync(photo => photo.Id == first.Id()));

        // Approuvee : une photo s'ajoute encore, plus rien ne se retire ; rejetee : plus d'ajout.
        await Factory.SetExpenseStatusAsync(expense, CashExpenseStatus.Approved);
        await AddPhotoAsync(box, expense, Jpeg(23));
        await box.Holder.DeleteAsync($"{url}/{second.Id()}").RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");
        await Factory.SetExpenseStatusAsync(expense, CashExpenseStatus.Rejected);
        await box.Holder.PostAsync(url, Metadata(Jpeg(24))).RefusedAsync(HttpStatusCode.UnprocessableEntity, "TRANSITION_INTERDITE");

        Assert.Multiple(() =>
        {
            Assert.That((removed.StatusCode, twice.StatusCode), Is.EqualTo((HttpStatusCode.NoContent, HttpStatusCode.NoContent)));
            Assert.That(read.Array("photos").Select(photo => photo.Id()), Is.EqualTo(new[] { second.Id() }));
            Assert.That(read.GetProperty("photoCount").GetInt32(), Is.EqualTo(1));
            Assert.That(read.Array("history").Count(item => item.Text("type") == "PhotoRemoved"), Is.EqualTo(1));
            Assert.That(kept.IsDeleted, Is.True, "suppression logique : rien n'est effacé");
        });
    }

    [Test]
    public async Task A_reason_allows_removing_the_last_photo_and_a_closed_box_still_receives_a_declared_file()
    {
        var (box, expense) = await NewExpenseAsync(noProof: "ReceiptLost");
        var url = ExpensePhotosUrl(box.Id, expense);
        var only = await AddPhotoAsync(box, expense, Jpeg(31));
        Assert.That((await box.Holder.DeleteAsync($"{url}/{only.Id()}")).StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        var jpeg = Jpeg(32);
        var declared = await AddPhotoAsync(box, expense, jpeg, upload: false);
        await Factory.CloseBoxDirectlyAsync(box.Id);

        await box.Holder.PostAsync(url, Metadata(Jpeg(33))).RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        await box.Holder.DeleteAsync($"{url}/{declared.Id()}").RefusedAsync(HttpStatusCode.UnprocessableEntity, "CAISSE_CLOTUREE");
        var uploaded = await UploadAsync(box.Holder, declared.Id(), jpeg).ExpectAsync(HttpStatusCode.OK);

        Assert.That(uploaded.Text("contentStatus"), Is.EqualTo("Uploaded"));
    }

    [Test]
    public async Task Only_who_sees_the_box_reads_the_receipt()
    {
        var (box, expense) = await NewExpenseAsync();
        var photo = await AddPhotoAsync(box, expense, Jpeg(41));
        var colleague = await NewChefAsync();
        await Factory.AssignDirectlyAsync(box.Site.Id, colleague.Account.Id);
        var name = "Contrôleur " + Guid.NewGuid().ToString("N")[..6];
        await Admin.PostAsync("/api/v1/roles", new { name, permissions = new[] { Permissions.CashExpensesControl } }).ExpectAsync(HttpStatusCode.Created);
        var assigned = await Factory.SignInAsync(name);
        var unassigned = await Factory.SignInAsync(name);
        await Factory.AssignDirectlyAsync(box.Site.Id, assigned.Account.Id);
        var conducteur = await Factory.SignInAsync(RoleNames.ConducteurTravaux);
        await Factory.AssignDirectlyAsync(box.Site.Id, conducteur.Account.Id);

        await colleague.GetAsync(PhotoContentUrl(photo.Id())).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await unassigned.GetAsync(PhotoContentUrl(photo.Id())).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await conducteur.GetAsync(PhotoContentUrl(photo.Id())).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        await UploadAsync(colleague, photo.Id(), Jpeg(41)).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await colleague.PostAsync(ExpensePhotosUrl(box.Id, expense), Metadata(Jpeg(42))).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await Direction.PostAsync(ExpensePhotosUrl(box.Id, expense), Metadata(Jpeg(42))).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
        var other = await OpenBoxAsync(holder: box.Holder);
        await box.Holder.PostAsync(ExpensePhotosUrl(other.Id, expense), Metadata(Jpeg(42))).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        await box.Holder.DeleteAsync($"{ExpensePhotosUrl(other.Id, expense)}/{photo.Id()}").RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        Assert.That((await assigned.GetAsync(PhotoContentUrl(photo.Id()))).StatusCode, Is.EqualTo(HttpStatusCode.OK));
        Assert.That((await Factory.CreateClient().GetAsync(PhotoContentUrl(photo.Id()))).StatusCode, Is.EqualTo(HttpStatusCode.Unauthorized));
    }

    [Test]
    public async Task A_receipt_never_appears_through_the_delivery_note_routes_nor_their_synchronisation()
    {
        var (box, expense) = await NewExpenseAsync();
        var received = await AddPhotoAsync(box, expense, Jpeg(51));
        var pending = await AddPhotoAsync(box, expense, Jpeg(52), upload: false);
        var conducteur = await Factory.SignInAsync(RoleNames.ConducteurTravaux);
        await Factory.AssignDirectlyAsync(box.Site.Id, conducteur.Account.Id);

        // Le chef et le conducteur ont DeliveryPhotos.View et Create sur ce chantier : la photo de depense reste introuvable.
        foreach (var session in new[] { conducteur, box.Holder, Admin })
        {
            await session.GetAsync(PhotoContentUrl(box.Site.Id, received.Id())).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");
        }

        await box.Holder.PutBytesAsync(PhotoContentUrl(box.Site.Id, pending.Id()), Jpeg(52)).RefusedAsync(HttpStatusCode.NotFound, "INTROUVABLE");

        foreach (var session in new[] { conducteur, box.Holder, Admin })
        {
            var (changes, deleted, _) = await session.PullAllAsync();
            var entities = changes.Concat(deleted).Select(row => row.GetProperty("entity").GetString()).Distinct().ToList();
            Assert.That(changes.Of("photo"), Is.Empty, $"{session.Account.Role} : RQ-03 et RQ-10, aucune ligne nouvelle sous « photo »");

            // Le conducteur n'a aucun droit sur la caisse (ni Use, ni Manage) : jamais la moindre entite de caisse.
            if (session == conducteur)
            {
                Assert.That(entities.Where(entity => entity!.StartsWith("cash", StringComparison.OrdinalIgnoreCase)), Is.Empty,
                    "le conducteur n'a pas de droit sur la caisse");
            }
        }

        // Retrait d'un justificatif : une pierre tombale « cashPhoto » (ADR 0025), jamais sous « photo » (RQ-03, RQ-10).
        var cursor = (await box.Holder.PullAllAsync()).Cursor;
        Assert.That((await box.Holder.DeleteAsync($"{ExpensePhotosUrl(box.Id, expense)}/{pending.Id()}")).StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        var after = await box.Holder.PullAllAsync(cursor);
        Assert.Multiple(() =>
        {
            Assert.That(after.Changes.Of("photo"), Is.Empty);
            Assert.That(after.Deleted.Where(row => row.GetProperty("entity").GetString() == "photo"), Is.Empty);
            Assert.That(
                after.Deleted.Where(row => row.GetProperty("entity").GetString() == "cashPhoto").Select(row => row.GetProperty("id").GetGuid()),
                Is.EqualTo(new[] { pending.Id() }));
        });
    }

    [Test]
    public async Task A_pending_receipt_never_expires()
    {
        var (box, expense) = await NewExpenseAsync();
        var jpeg = Jpeg(61);
        var photo = await AddPhotoAsync(box, expense, jpeg, upload: false);
        var old = Factory.Time.GetUtcNow().AddDays(-8);
        await Factory.DbAsync(db => db.Photos.Where(row => row.Id == photo.Id()).ExecuteUpdateAsync(set => set.SetProperty(row => row.CreatedAt, old)));

        await using (var scope = Factory.Services.CreateAsyncScope())
        {
            await scope.ServiceProvider.GetRequiredService<PhotoMaintenance>().RunAsync();
        }

        var read = await ReadExpenseAsync(box, expense);
        var uploaded = await UploadAsync(box.Holder, photo.Id(), jpeg).ExpectAsync(HttpStatusCode.OK);
        Assert.Multiple(() =>
        {
            Assert.That(read.Array("photos").Select(row => row.Id()), Is.EqualTo(new[] { photo.Id() }), "RQ-05 : une semaine sans réseau ne perd pas un reçu");
            Assert.That(uploaded.Text("contentStatus"), Is.EqualTo("Uploaded"));
        });
    }
}
