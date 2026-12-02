using System.Net;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using Microsoft.EntityFrameworkCore;
using static Chantier.IntegrationTests.Support.CashTestKit;

namespace Chantier.IntegrationTests.Cash;

/// <summary>RQ-08, A-14 : sans le reglage <c>Cash:AllowOpening</c>, aucune caisse ne s'ouvre (tant que la cloture n'existe pas).</summary>
[TestFixture]
public class CashOpeningSwitchTests
{
    /// <param name="environment">Environnement de l'hote.</param>
    /// <param name="setting">Valeur du reglage ; <c>null</c> = celle des fichiers livres.</param>
    [TestCase("Production", null)]
    [TestCase("Production", "false")]
    [TestCase("Development", "false")]
    public async Task Opening_is_refused_and_nothing_is_created(string environment, string? setting)
    {
        var database = await SqlServerFixture.CreateDatabaseAsync("cashoff");
        try
        {
            using var factory = new ChantierWebApplicationFactory { EnvironmentName = environment };
            factory.Settings["ConnectionStrings:ChantierDb"] = database;
            if (setting is not null)
            {
                factory.Settings["Cash:AllowOpening"] = setting;
            }

            var direction = await factory.SignInAsync(RoleNames.Direction);
            var chef = await factory.SignInAsync(RoleNames.ChefChantier);
            var site = await factory.SeedSiteAsync(members: [chef.Account.Id]);

            await direction.PostAsync(Boxes, OpenBody(chef.Account.Id, site.Id)).RefusedAsync(HttpStatusCode.Forbidden, "INTERDIT");
            var settings = await direction.GetAsync(Settings).ExpectAsync(HttpStatusCode.OK);
            var written = await factory.DbAsync(async db => (
                await db.CashBoxes.CountAsync(),
                await db.CashTransfers.CountAsync(),
                await db.CashEvents.CountAsync(),
                await db.SiteCounters.SumAsync(counter => counter.LastValue)));

            Assert.Multiple(() =>
            {
                Assert.That(settings.GetProperty("openingEnabled").GetBoolean(), Is.False);
                Assert.That(written, Is.EqualTo((0, 0, 0, 0)));
            });
        }
        finally
        {
            await SqlServerFixture.DropDatabaseAsync(database);
        }
    }
}
