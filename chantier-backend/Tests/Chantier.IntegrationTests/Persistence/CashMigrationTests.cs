using Chantier.Core.Entities.Materials;
using Chantier.Core.Materials;
using Chantier.Core.Sites;
using Chantier.IntegrationTests.Support;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace Chantier.IntegrationTests.Persistence;

/// <summary>
/// RQ-04, ADR 0025 : la migration <c>AddCashBoxes</c> sur une base qui contient deja des livraisons avec photos (aucune perte), et le retour arriere refuse
/// plutot que de supprimer quoi que ce soit.
/// </summary>
[TestFixture]
public class CashMigrationTests
{
    private const string Previous = "AddProductPrices";
    private const string Migration = "AddCashBoxes";

    private sealed record PhotoRow(Guid Id, Guid DeliveryId, string ContentStatus, string? StorageKey, long SizeBytes, string Sha256, bool Deleted);

    private static async Task<List<PhotoRow>> PhotosAsync(string connection)
    {
        await using var sql = new SqlConnection(connection);
        await sql.OpenAsync();
        await using var command = sql.CreateCommand();
        command.CommandText = "SELECT Id, DeliveryId, ContentStatus, StorageKey, SizeBytes, Sha256, CASE WHEN DeletedAt IS NULL THEN 0 ELSE 1 END FROM Photos ORDER BY Id";
        await using var reader = await command.ExecuteReaderAsync();
        var rows = new List<PhotoRow>();
        while (await reader.ReadAsync())
        {
            rows.Add(new PhotoRow(
                reader.GetGuid(0), reader.GetGuid(1), reader.GetString(2), reader.IsDBNull(3) ? null : reader.GetString(3), reader.GetInt64(4),
                reader.GetString(5), reader.GetInt32(6) == 1));
        }

        return rows;
    }

    private static async Task RunAsync(Microsoft.EntityFrameworkCore.DbContext db, IMigrator migrator, bool byScript, string from, string to)
    {
        if (!byScript)
        {
            await migrator.MigrateAsync(to);
            return;
        }

        var script = migrator.GenerateScript(from, to, MigrationsSqlGenerationOptions.Idempotent);
        foreach (var batch in System.Text.RegularExpressions.Regex.Split(script, @"^GO\s*$", System.Text.RegularExpressions.RegexOptions.Multiline).Where(batch => !string.IsNullOrWhiteSpace(batch)))
        {
            // Accolades du script (aucune) : executees telles quelles.
            await db.Database.ExecuteSqlRawAsync(batch);
        }
    }

    /// <param name="byScript">Vrai : le script idempotent du deploiement ; faux : la migration appliquee par le serveur.</param>
    [TestCase(false)]
    [TestCase(true)]
    public async Task Existing_delivery_photos_are_untouched_and_old_sites_receive_the_cash_counters(bool byScript)
    {
        var connection = await SqlServerFixture.CreateDatabaseAsync("cashmig");
        try
        {
            await using var db = SyncTestKit.CreateContext(connection);
            var migrator = db.GetService<IMigrator>();
            await migrator.MigrateAsync(Previous);

            var site = TestDb.NewSite();
            db.Sites.Add(site);
            await db.SaveChangesAsync();
            var delivery = Delivery.Create(
                site.Id, "LIV-001", null, null,
                new ValidatedDeliveryFields(null, "Fournisseur fictif", null, "Sable", new Quantity(4m, MeasureUnit.CubicMeter), new DateOnly(2026, 11, 20), "BL-1", Conformity.Conform, null, null),
                null, UnattachedReason.RequestMissing, null);
            db.Deliveries.Add(delivery);
            await db.SaveChangesAsync();
            // Un chantier d'avant la caisse n'a pas ses compteurs.
            await db.Database.ExecuteSqlAsync($"DELETE FROM SiteCounters WHERE SiteId = {site.Id} AND Prefix IN ('CAI','ALM','DEC','RET','ARR')");
            await db.Database.ExecuteSqlAsync($"UPDATE SiteCounters SET LastValue = 7 WHERE SiteId = {site.Id} AND Prefix = 'LIV'");

            var author = Guid.CreateVersion7();
            foreach (var (status, key, deletedAt) in new[] { ("Uploaded", "a/2026/11/b.jpg", (DateTimeOffset?)null), ("Pending", null, null), ("Uploaded", "a/2026/11/c.jpg", DateTimeOffset.UtcNow) })
            {
                await db.Database.ExecuteSqlAsync($@"
INSERT INTO Photos (Id, SiteId, ClientId, DeliveryId, TakenAt, ContentType, SizeBytes, Sha256, StorageKey, ContentStatus, CreatedAt, CreatedBy, DeletedAt)
VALUES ({Guid.CreateVersion7()}, {site.Id}, {Guid.NewGuid()}, {delivery.Id}, SYSDATETIMEOFFSET(), N'image/jpeg', 1234, {new string('a', 64)}, {key}, {status}, SYSDATETIMEOFFSET(), {author}, {deletedAt})");
            }

            var before = await PhotosAsync(connection);

            await RunAsync(db, migrator, byScript, Previous, Migration);

            var counters = await db.SiteCounters.AsNoTracking().Where(counter => counter.SiteId == site.Id).ToDictionaryAsync(counter => counter.Prefix, counter => counter.LastValue);
            var after = await PhotosAsync(connection);
            var expensePhotos = await db.Photos.IgnoreQueryFilters().CountAsync(photo => photo.CashExpenseId != null);
            var orphan = Assert.ThrowsAsync<SqlException>(() => db.Database.ExecuteSqlRawAsync("UPDATE Photos SET DeliveryId = NULL"));

            Assert.Multiple(() =>
            {
                Assert.That(before, Has.Count.EqualTo(3));
                Assert.That(after, Is.EqualTo(before), "aucune photo de bon modifiée ni perdue");
                Assert.That(expensePhotos, Is.Zero);
                Assert.That(counters.Keys, Is.EquivalentTo(NumberPrefixes.All));
                Assert.That(counters["LIV"], Is.EqualTo(7), "les compteurs existants ne bougent pas");
                Assert.That(new[] { "CAI", "ALM", "DEC", "RET", "ARR" }.Select(prefix => counters[prefix]), Is.All.Zero);
                Assert.That(orphan!.Message, Does.Contain("CK_Photos_OneLink"), "une photo a toujours exactement un lien");
            });

            // Sans donnee de caisse, le retour arriere passe et garde les photos de bon.
            await RunAsync(db, migrator, byScript, Migration, Previous);
            Assert.That(await PhotosAsync(connection), Is.EqualTo(before));
        }
        finally
        {
            await SqlServerFixture.DropDatabaseAsync(connection);
        }
    }

    [TestCase("photo")]
    [TestCase("box")]
    public async Task Going_back_is_refused_with_a_clear_message_as_soon_as_cash_data_exists(string data)
    {
        var connection = await SqlServerFixture.CreateDatabaseAsync("cashdown");
        try
        {
            await using var db = SyncTestKit.CreateContext(connection);
            var migrator = db.GetService<IMigrator>();
            await migrator.MigrateAsync();
            var site = TestDb.NewSite();
            db.Sites.Add(site);
            var holder = await TestDb.AddUserAsync(db);
            var box = Chantier.Core.Entities.Cash.CashBox.Open(site.Id, holder.Id, "CAI-001", new DateOnly(2026, 11, 23), null, Guid.NewGuid(), null);
            db.CashBoxes.Add(box);
            if (data == "photo")
            {
                var category = Chantier.Core.Entities.Cash.CashCategory.Create("Matériaux", null, 1);
                db.CashCategories.Add(category);
                var expense = Chantier.Core.Entities.Cash.CashExpense.Create(
                    box, "DEC-001", new Chantier.Core.Entities.Cash.ValidatedCashExpense(10m, new DateOnly(2026, 11, 24), category.Id, null, null, null, "ReceiptLost"), Guid.NewGuid(), null);
                db.CashExpenses.Add(expense);
                db.Photos.Add(Photo.CreateForExpense(site.Id, expense.Id, Guid.NewGuid(), null, DateTimeOffset.UtcNow, 10, new string('b', 64)));
            }

            await db.SaveChangesAsync();

            var refusal = Assert.CatchAsync<Exception>(() => migrator.MigrateAsync(Previous));

            await using var check = SyncTestKit.CreateContext(connection);
            Assert.Multiple(async () =>
            {
                Assert.That(refusal!.ToString(), Does.Contain(data == "photo" ? "des photos de dépense de caisse existent" : "des caisses existent"));
                Assert.That(await check.CashBoxes.CountAsync(), Is.EqualTo(1), "rien n'est supprimé");
                Assert.That(await check.Photos.CountAsync(), Is.EqualTo(data == "photo" ? 1 : 0));
                Assert.That(await check.Database.GetAppliedMigrationsAsync(), Has.Some.EndsWith("_" + Migration));
            });
        }
        finally
        {
            await SqlServerFixture.DropDatabaseAsync(connection);
        }
    }
}
