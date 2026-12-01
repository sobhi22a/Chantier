using System.Net;
using System.Text.Json;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.RequestsTestKit;
using static Chantier.IntegrationTests.Support.SyncTestKit;

namespace Chantier.IntegrationTests.Materials;

/// <summary>ADR 0020 : libelles des statuts systeme et sous-statuts libres, poses a la main et sans effet sur les regles.</summary>
[TestFixture]
public class RequestStatusTests : MaterialsFixtureBase
{
    private const string Statuses = "/api/v1/request-statuses";

    private const string SubStatuses = "/api/v1/request-statuses/sub-statuses";

    private static string Unique(string name) => $"{name} {Guid.NewGuid().ToString("N")[..6]}";

    private static Dictionary<string, object?> Body(string name, string? parent = "Validated", string color = "yellow", int? sortOrder = null, string? version = null) => new()
    {
        ["parentStatus"] = parent,
        ["nameFr"] = name,
        ["nameAr"] = "طلب عرض",
        ["color"] = color,
        ["sortOrder"] = sortOrder,
        ["version"] = version,
    };

    private async Task<JsonElement> NewSubStatusAsync(string parent = "Validated", string? name = null)
    {
        var response = await Admin.PostAsync(SubStatuses, Body(name ?? Unique("Devis demandé"), parent));
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
        return await response.JsonAsync();
    }

    private Task<HttpResponseMessage> SetAsync(ApiSession session, Guid siteId, Guid requestId, Guid? subStatusId)
        => session.PostAsync($"{RequestUrl(siteId, requestId)}/sub-status", new { subStatusId });

    private async Task<Guid> ValidatedLineAsync(Guid siteId)
    {
        var id = await Chef.NewRequestIdAsync(siteId, CementId);
        await Conducteur.PostAsync($"{RequestUrl(siteId, id)}/approve");
        return id;
    }

    private async Task<JsonElement> ReadAsync(Guid siteId, Guid requestId)
        => await (await Conducteur.GetAsync(RequestUrl(siteId, requestId))).JsonAsync();

    [Test]
    public async Task Only_the_administrator_manages_sub_statuses_and_everyone_reads_them()
    {
        var created = await NewSubStatusAsync();

        var forbidden = await Conducteur.PostAsync(SubStatuses, Body(Unique("Interdit")));
        var forbiddenDelete = await Achats.DeleteAsync($"{SubStatuses}/{created.Id()}");
        var reads = await Task.WhenAll(AllSessions.Select(session => session.GetAsync(Statuses)));

        Assert.Multiple(async () =>
        {
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(forbiddenDelete.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(reads.Select(response => response.StatusCode), Is.All.EqualTo(HttpStatusCode.OK));
            var catalogue = await reads[0].JsonAsync();
            Assert.That(catalogue.GetProperty("subStatuses").EnumerateArray().Select(item => item.Id()), Does.Contain(created.Id()));
        });
    }

    [Test]
    public async Task A_name_is_unique_within_its_system_status_and_the_entry_is_checked()
    {
        var name = Unique("Camion en route");
        await NewSubStatusAsync("Ordered", name);

        var duplicate = await Admin.PostAsync(SubStatuses, Body($"  {name.ToUpperInvariant()} ", "Ordered"));
        var elsewhere = await Admin.PostAsync(SubStatuses, Body(name, "PartiallyDelivered"));
        var wrongColor = await Admin.PostAsync(SubStatuses, Body(Unique("Rose"), color: "pink"));
        var noParent = await Admin.PostAsync(SubStatuses, Body(Unique("Orphelin"), parent: null));

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeOf(duplicate), Is.EqualTo("SOUS_STATUT_EXISTANT"));
            Assert.That(elsewhere.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(wrongColor.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(noParent.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
        });
    }

    [Test]
    public async Task A_sub_status_is_set_by_hand_traced_and_removed()
    {
        var site = (await NewSiteAsync()).Id;
        var id = await ValidatedLineAsync(site);
        var name = Unique("Devis demandé");
        var subStatus = await NewSubStatusAsync(name: name);

        var set = await SetAsync(Achats, site, id, subStatus.Id());
        var again = await SetAsync(Achats, site, id, subStatus.Id());
        var team = await SetAsync(Equipe, site, id, null);
        var read = await ReadAsync(site, id);
        var removed = await (await SetAsync(Chef, site, id, null)).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(set.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(again.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(team.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(read.GetProperty("status").GetString(), Is.EqualTo("Validated"), "le statut systeme ne change pas");
            Assert.That(read.GetProperty("subStatus").GetProperty("nameFr").GetString(), Is.EqualTo(name));
            Assert.That(read.GetProperty("subStatus").GetProperty("color").GetString(), Is.EqualTo("yellow"));
            Assert.That(read.HistoryTypes().Count(type => type == "SubStatusChanged"), Is.EqualTo(1), "le renvoi n'ecrit rien");
            var change = read.GetProperty("history").EnumerateArray().Last().GetProperty("changes")[0];
            Assert.That(change.GetProperty("field").GetString(), Is.EqualTo("subStatus"));
            Assert.That(change.GetProperty("new").GetString(), Is.EqualTo(name));
            Assert.That(removed.TryGetProperty("subStatus", out _), Is.False);
        });
    }

    [Test]
    public async Task A_sub_status_follows_its_system_status_and_disappears_when_the_status_changes()
    {
        var site = (await NewSiteAsync()).Id;
        var id = await Chef.NewRequestIdAsync(site, CementId);
        var onRequested = await NewSubStatusAsync("Requested");
        var onValidated = await NewSubStatusAsync("Validated");
        var inactive = await NewSubStatusAsync("Requested");
        await Admin.PostAsync($"{SubStatuses}/{inactive.Id()}/deactivate");

        var otherStatus = await SetAsync(Conducteur, site, id, onValidated.Id());
        var disabled = await SetAsync(Conducteur, site, id, inactive.Id());
        var unknown = await SetAsync(Conducteur, site, id, Guid.NewGuid());
        await SetAsync(Conducteur, site, id, onRequested.Id());
        await Conducteur.PostAsync($"{RequestUrl(site, id)}/approve");
        var approved = await ReadAsync(site, id);

        Assert.Multiple(async () =>
        {
            Assert.That(await CodeOf(otherStatus), Is.EqualTo("SOUS_STATUT_INCOMPATIBLE"));
            Assert.That(await CodeOf(disabled), Is.EqualTo("SOUS_STATUT_INACTIF"));
            Assert.That(unknown.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(approved.GetProperty("status").GetString(), Is.EqualTo("Validated"));
            Assert.That(approved.TryGetProperty("subStatus", out _), Is.False);
        });
    }

    [Test]
    public async Task A_used_sub_status_is_kept_and_a_rename_reaches_the_phones()
    {
        var site = (await NewSiteAsync()).Id;
        var id = await ValidatedLineAsync(site);
        var used = await NewSubStatusAsync();
        var unused = await NewSubStatusAsync();
        await SetAsync(Achats, site, id, used.Id());
        var (_, _, cursor) = await Chef.PullAllAsync(siteId: site);

        var renamed = Unique("Devis reçu");
        var update = await Admin.PutAsync($"{SubStatuses}/{used.Id()}", Body(renamed, color: "green", version: used.GetProperty("version").GetString()));
        var stale = await Admin.PutAsync($"{SubStatuses}/{used.Id()}", Body(Unique("Perime"), version: used.GetProperty("version").GetString()));
        var (changes, _, _) = await Chef.PullAllAsync(cursor, siteId: site);
        var refused = await Admin.DeleteAsync($"{SubStatuses}/{used.Id()}");
        await Admin.PostAsync($"{SubStatuses}/{used.Id()}/deactivate");
        var kept = await ReadAsync(site, id);
        var deleted = await Admin.DeleteAsync($"{SubStatuses}/{unused.Id()}");
        var deletedAgain = await Admin.DeleteAsync($"{SubStatuses}/{unused.Id()}");

        Assert.Multiple(async () =>
        {
            Assert.That(update.StatusCode, Is.EqualTo(HttpStatusCode.OK), await update.Content.ReadAsStringAsync());
            Assert.That(stale.StatusCode, Is.EqualTo(HttpStatusCode.Conflict));
            var data = changes.Of("request").Single().GetProperty("data");
            Assert.That(data.GetProperty("subStatus").GetProperty("nameFr").GetString(), Is.EqualTo(renamed));
            Assert.That(data.GetProperty("subStatus").GetProperty("color").GetString(), Is.EqualTo("green"));
            Assert.That(await CodeOf(refused), Is.EqualTo("SOUS_STATUT_UTILISE"));
            Assert.That(kept.GetProperty("subStatus").GetProperty("nameFr").GetString(), Is.EqualTo(renamed));
            Assert.That(deleted.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(deletedAgain.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
        });
    }

    [Test]
    public async Task A_system_status_can_be_relabelled_and_reset_and_the_mobile_settings_carry_it()
    {
        var saved = await Admin.PutAsync($"{Statuses}/Ordered", new { labelFr = "Chez le fournisseur", color = "cyan" });
        var wrong = await Admin.PutAsync($"{Statuses}/Ordered", new { color = "pink" });
        var forbidden = await Conducteur.PutAsync($"{Statuses}/Ordered", new { labelFr = "Non" });
        var settings = await (await Chef.GetAsync("/api/v1/settings/materials")).JsonAsync();
        await Admin.PutAsync($"{Statuses}/Ordered", new { labelFr = "", color = (string?)null });
        var reset = await (await Chef.GetAsync("/api/v1/settings/materials")).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(saved.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(wrong.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(forbidden.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            var label = settings.GetProperty("statusLabels").EnumerateArray().Single();
            Assert.That(label.GetProperty("status").GetString(), Is.EqualTo("Ordered"));
            Assert.That(label.GetProperty("labelFr").GetString(), Is.EqualTo("Chez le fournisseur"));
            Assert.That(label.GetProperty("color").GetString(), Is.EqualTo("cyan"));
            Assert.That(reset.GetProperty("statusLabels").GetArrayLength(), Is.Zero);
        });
    }
}
