using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace Chantier.IntegrationTests.Persistence;

/// <summary>ADR 0019 : la migration <c>AddRequestGroups</c> sur une base qui contient deja des demandes.</summary>
[TestFixture]
public class RequestGroupMigrationTests
{
    /// <param name="byScript">Vrai : le script idempotent du deploiement (en un seul lot SQL) ; faux : la migration appliquee par le serveur.</param>
    [TestCase(false)]
    [TestCase(true)]
    public async Task Each_existing_request_receives_its_own_header_with_the_same_number(bool byScript)
    {
        var connection = await SqlServerFixture.CreateDatabaseAsync("groups");
        try
        {
            await using var db = SyncTestKit.CreateContext(connection);
            var migrator = db.GetService<IMigrator>();
            await migrator.MigrateAsync("AddPurchaseOrders");

            var site = TestDb.NewSite();
            db.Sites.Add(site);
            await db.SaveChangesAsync();

            var live = Guid.CreateVersion7();
            var deleted = Guid.CreateVersion7();
            var author = Guid.CreateVersion7();
            foreach (var (id, number, deletedAt) in new[] { (live, "DEM-001", (DateTimeOffset?)null), (deleted, "DEM-002", DateTimeOffset.UtcNow) })
            {
                await db.Database.ExecuteSqlAsync($@"
INSERT INTO MaterialRequests (Id, SiteId, Number, FreeProductName, Quantity, Unit, NeededBy, Priority, Status, ReceivedQuantity, IsSettled, CreatedAt, CreatedBy, DeletedAt)
VALUES ({id}, {site.Id}, {number}, N'Poignées', 4, N'u', '2026-12-01', N'Normal', N'Requested', 0, 0, SYSDATETIMEOFFSET(), {author}, {deletedAt})");
            }

            if (byScript)
            {
                var script = migrator.GenerateScript("AddPurchaseOrders", "AddRequestGroups", MigrationsSqlGenerationOptions.Idempotent);
                foreach (var batch in System.Text.RegularExpressions.Regex.Split(script, @"^GO\s*$", System.Text.RegularExpressions.RegexOptions.Multiline).Where(batch => !string.IsNullOrWhiteSpace(batch)))
                {
                    await db.Database.ExecuteSqlRawAsync(batch);
                }
            }
            else
            {
                await migrator.MigrateAsync("AddRequestGroups");
            }

            // La lecture passe par le modele courant : les migrations suivantes sont appliquees d'abord.
            await migrator.MigrateAsync();

            var requests = await db.MaterialRequests.AsNoTracking().IgnoreQueryFilters().OrderBy(request => request.Number).ToListAsync();
            var groups = await db.RequestGroups.AsNoTracking().IgnoreQueryFilters().OrderBy(group => group.Number).ToListAsync();

            Assert.Multiple(() =>
            {
                Assert.That(requests.Select(request => request.GroupId), Is.EqualTo(new[] { live, deleted }), "l'en-tete reprend l'identifiant de la demande");
                Assert.That(requests.Select(request => request.LineNumber), Is.All.EqualTo(1));
                Assert.That(groups.Select(group => group.Id), Is.EqualTo(new[] { live, deleted }));
                Assert.That(groups.Select(group => group.Number), Is.EqualTo(new[] { "DEM-001", "DEM-002" }));
                Assert.That(groups.Select(group => group.SiteId), Is.All.EqualTo(site.Id));
                Assert.That(groups.Select(group => group.CreatedBy), Is.All.EqualTo(author));
                Assert.That(groups.Select(group => group.IsDeleted), Is.EqualTo(new[] { false, true }));
            });
        }
        finally
        {
            await SqlServerFixture.DropDatabaseAsync(connection);
        }
    }
}
