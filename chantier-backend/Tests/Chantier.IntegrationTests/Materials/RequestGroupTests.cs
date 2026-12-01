using System.Net;
using System.Text.Json;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.MaterialsSyncKit;
using static Chantier.IntegrationTests.Support.RequestsTestKit;
using static Chantier.IntegrationTests.Support.SyncTestKit;

namespace Chantier.IntegrationTests.Materials;

/// <summary>ADR 0019 : une demande = un en-tete (DEM-nnn) et des lignes, creees d'un coup (tout ou rien) ou une a une par la synchronisation.</summary>
[TestFixture]
public class RequestGroupTests : MaterialsFixtureBase
{
    private static string GroupsUrl(Guid siteId) => $"/api/v1/sites/{siteId}/request-groups";

    private Dictionary<string, object?> Line(decimal value = 300m, string? unit = "sac", string? neededBy = null, Guid? productId = null) => new()
    {
        ["productId"] = productId ?? CementId,
        ["quantity"] = unit is null ? new { value } : new { value, unit },
        ["neededBy"] = neededBy ?? FutureDate(),
        ["priority"] = "Normal",
    };

    private static Dictionary<string, object?> Body(IEnumerable<Dictionary<string, object?>> lines, Guid? clientId = null, string? note = null) => new()
    {
        ["clientId"] = clientId ?? Guid.NewGuid(),
        ["note"] = note,
        ["lines"] = lines.ToList(),
    };

    private async Task<JsonElement> NewGroupAsync(Guid siteId, int lines, string? note = null)
    {
        var response = await Chef.PostAsync(GroupsUrl(siteId), Body(Enumerable.Range(1, lines).Select(index => Line(index * 10m)), note: note));
        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created), await response.Content.ReadAsStringAsync());
        return await response.JsonAsync();
    }

    private static List<JsonElement> LinesOf(JsonElement group) => group.GetProperty("lines").EnumerateArray().ToList();

    private static List<string> NumbersOf(JsonElement group) => LinesOf(group).Select(line => line.Number()).ToList();

    [Test]
    public async Task A_request_of_several_products_takes_one_number_and_numbers_its_lines()
    {
        var site = (await NewSiteAsync()).Id;

        var group = await NewGroupAsync(site, 3, "  Coulage de la dalle  ");
        var second = (await Chef.CreateRequestAsync(site, RequestBody(CementId)));
        var lines = LinesOf(group);
        var detail = await (await Conducteur.GetAsync(RequestUrl(site, lines[1].Id()))).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(group.Number(), Is.EqualTo("DEM-001"));
            Assert.That(group.GetProperty("note").GetString(), Is.EqualTo("Coulage de la dalle"));
            Assert.That(NumbersOf(group), Is.EqualTo(new[] { "DEM-001", "DEM-001/02", "DEM-001/03" }));
            Assert.That(lines.Select(line => line.GetProperty("lineNumber").GetInt32()), Is.EqualTo(new[] { 1, 2, 3 }));
            Assert.That(lines.Select(line => line.GetProperty("groupId").GetGuid()).Distinct(), Has.Exactly(1).Items);
            Assert.That(lines.Select(line => line.GetProperty("lineCount").GetInt32()), Is.All.EqualTo(3));
            Assert.That(lines.Select(line => line.TryGetProperty("possibleDuplicateOf", out var duplicate) && duplicate.ValueKind != JsonValueKind.Null), Is.All.False,"les lignes d'une demande ne sont pas des doublons entre elles");
            Assert.That(detail.GetProperty("groupNote").GetString(), Is.EqualTo("Coulage de la dalle"));
            Assert.That(detail.GetProperty("lines").EnumerateArray().Select(line => line.Number()), Is.EqualTo(NumbersOf(group)));
            Assert.That(detail.HistoryTypes(), Is.EqualTo(new[] { "Created" }));
            Assert.That(second.Number(), Is.EqualTo("DEM-002"), "un seul numero consomme par la demande de trois lignes");
            Assert.That(second.GetProperty("lineCount").GetInt32(), Is.EqualTo(1));
        });
    }

    [Test]
    public async Task Each_line_follows_its_own_status()
    {
        var site = (await NewSiteAsync()).Id;
        var lines = LinesOf(await NewGroupAsync(site, 2));

        var approved = await Conducteur.PostAsync($"{RequestUrl(site, lines[1].Id())}/approve");
        var first = await (await Conducteur.GetAsync(RequestUrl(site, lines[0].Id()))).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(approved.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That(first.GetProperty("status").GetString(), Is.EqualTo("Requested"));
            Assert.That(
                first.GetProperty("groupStatuses").EnumerateArray().Select(entry => $"{entry.GetProperty("status").GetString()}:{entry.GetProperty("count").GetInt32()}"),
                Is.EquivalentTo(new[] { "Requested:1", "Validated:1" }));
            Assert.That(first.GetProperty("lines").EnumerateArray().Select(line => line.GetProperty("status").GetString()), Is.EqualTo(new[] { "Requested", "Validated" }));
        });
    }

    [Test]
    public async Task Searching_the_request_number_finds_all_its_lines_in_order()
    {
        var site = (await NewSiteAsync()).Id;
        await NewGroupAsync(site, 12);
        await NewGroupAsync(site, 1);

        var found = await (await Chef.GetAsync($"{RequestsUrl(site)}?q=DEM-001&sort=number&pageSize=50")).JsonAsync();

        Assert.That(
            found.GetProperty("items").EnumerateArray().Select(item => item.Number()),
            Is.EqualTo(new[] { "DEM-001" }.Concat(Enumerable.Range(2, 11).Select(rank => $"DEM-001/{rank:00}"))));
    }

    [Test]
    public async Task One_refused_line_refuses_the_whole_request_without_consuming_a_number()
    {
        var site = (await NewSiteAsync()).Id;

        var rules = await Chef.PostAsync(GroupsUrl(site), Body([Line(), Line(2.5m), Line(unit: null)]));
        var fields = await Chef.PostAsync(GroupsUrl(site), Body([Line(), new Dictionary<string, object?>(Line()) { ["neededBy"] = null }]));
        var count = await Factory.CountRequestsAsync(site);
        var next = await NewGroupAsync(site, 1);

        var rulesBody = await rules.JsonAsync();
        var fieldsBody = await fields.JsonAsync();
        Assert.Multiple(() =>
        {
            Assert.That(rules.StatusCode, Is.EqualTo(HttpStatusCode.UnprocessableEntity));
            Assert.That(rulesBody.GetProperty("code").GetString(), Is.EqualTo("QUANTITE_ENTIERE_REQUISE"));
            Assert.That(rulesBody.GetProperty("errors").GetProperty("lines[1]")[0].GetString(), Is.EqualTo("QUANTITE_ENTIERE_REQUISE"));
            Assert.That(rulesBody.GetProperty("errors").GetProperty("lines[2]")[0].GetString(), Is.EqualTo("UNITE_OBLIGATOIRE"));
            Assert.That(rulesBody.GetProperty("errors").TryGetProperty("lines[0]", out _), Is.False);
            Assert.That(fields.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(fieldsBody.GetProperty("code").GetString(), Is.EqualTo("DATE_INVALIDE"));
            Assert.That(fieldsBody.GetProperty("errors").TryGetProperty("lines[1].neededBy", out _), Is.True);
            Assert.That(count, Is.Zero);
            Assert.That(next.Number(), Is.EqualTo("DEM-001"));
        });
    }

    [Test]
    public async Task The_same_client_id_returns_the_same_request()
    {
        var site = (await NewSiteAsync()).Id;
        var clientId = Guid.NewGuid();
        var body = Body([Line(10m), Line(20m)], clientId);

        var responses = await Task.WhenAll(Enumerable.Range(0, 6).Select(_ => Chef.PostAsync(GroupsUrl(site), body)));
        var otherLines = await Chef.PostAsync(GroupsUrl(site), Body([Line()], clientId));
        var someoneElse = await Conducteur.PostAsync(GroupsUrl(site), body);

        var groups = await Task.WhenAll(responses.Select(response => response.JsonAsync()));
        Assert.Multiple(async () =>
        {
            Assert.That(responses.Count(response => response.StatusCode == HttpStatusCode.Created), Is.EqualTo(1));
            Assert.That(responses.Count(response => response.StatusCode == HttpStatusCode.OK), Is.EqualTo(5));
            Assert.That(groups.Select(group => group.Id()).Distinct(), Has.Exactly(1).Items);
            Assert.That(await Factory.CountRequestsAsync(site), Is.EqualTo(2));
            Assert.That(otherLines.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(someoneElse.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
        });
    }

    [Test]
    public async Task Requests_created_at_the_same_time_get_distinct_numbers()
    {
        var site = (await NewSiteAsync()).Id;

        var groups = await Task.WhenAll(Enumerable.Range(0, 8).Select(_ => NewGroupAsync(site, 2)));

        Assert.That(groups.Select(group => group.Number()), Is.EquivalentTo(Enumerable.Range(1, 8).Select(index => $"DEM-{index:000}")));
    }

    [Test]
    public async Task The_number_of_lines_and_the_rights_are_checked()
    {
        var site = (await NewSiteAsync()).Id;

        var empty = await Chef.PostAsync(GroupsUrl(site), Body([]));
        var tooMany = await Chef.PostAsync(GroupsUrl(site), Body(Enumerable.Range(0, 31).Select(_ => Line())));
        var longNote = await Chef.PostAsync(GroupsUrl(site), Body([Line()], note: new string('a', 201)));
        var direction = await Direction.PostAsync(GroupsUrl(site), Body([Line()]));
        var elsewhere = await Chef.PostAsync(GroupsUrl(Guid.NewGuid()), Body([Line()]));

        Assert.Multiple(() =>
        {
            Assert.That(empty.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(tooMany.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(longNote.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(direction.StatusCode, Is.EqualTo(HttpStatusCode.Forbidden));
            Assert.That(elsewhere.StatusCode, Is.EqualTo(HttpStatusCode.NotFound));
        });
    }

    // --- Synchronisation ---

    private Dictionary<string, object?> SyncLine(Guid siteId, Guid groupClientId, Guid? clientId = null, decimal value = 300m, string? note = "Dalle jeudi")
        => RequestCreate(clientId ?? Guid.NewGuid(), siteId, CementId, value, overrides: payload =>
        {
            payload["groupClientId"] = groupClientId;
            payload["groupNote"] = note;
        });

    [Test]
    public async Task Lines_entered_offline_join_the_same_request()
    {
        var site = (await NewSiteAsync()).Id;
        var group = Guid.NewGuid();
        var firstClientId = Guid.NewGuid();
        var first = SyncLine(site, group, firstClientId);

        var batch = await Chef.PushAsync(first, SyncLine(site, group, value: 20m, note: "ignoree"));
        var again = await Chef.PushAsync(first);
        var later = await Chef.PushAsync(SyncLine(site, group, value: 30m));
        var alone = await Chef.PushAsync(RequestCreate(Guid.NewGuid(), site, CementId));
        var (changes, _, _) = await Equipe.PullAllAsync(siteId: site);
        var rows = changes.Of("request").Select(row => row.GetProperty("data")).OrderBy(data => data.Number(), StringComparer.Ordinal).ToList();

        Assert.Multiple(() =>
        {
            Assert.That(batch.EnumerateArray().Select(result => result.Status()), Is.All.EqualTo("applied"));
            Assert.That(again[0].Status(), Is.EqualTo("duplicate"));
            Assert.That(later[0].Status(), Is.EqualTo("applied"));
            Assert.That(alone[0].Status(), Is.EqualTo("applied"));
            Assert.That(rows.Select(data => data.Number()), Is.EqualTo(new[] { "DEM-001", "DEM-001/02", "DEM-001/03", "DEM-002" }));
            Assert.That(rows.Take(3).Select(data => data.GetProperty("groupId").GetGuid()).Distinct(), Has.Exactly(1).Items);
            Assert.That(rows.Take(3).Select(data => data.GetProperty("groupNote").GetString()), Is.All.EqualTo("Dalle jeudi"));
            Assert.That(rows.Select(data => data.GetProperty("lineNumber").GetInt32()), Is.EqualTo(new[] { 1, 2, 3, 1 }));
            Assert.That(rows.Take(3).Select(data => data.GetProperty("groupClientId").GetGuid()), Is.All.EqualTo(group));
            Assert.That(rows.Select(data => data.TryGetProperty("lineCount", out _) || data.TryGetProperty("lines", out _) || data.TryGetProperty("groupStatuses", out _)), Is.All.False);
        });
    }

    [Test]
    public async Task Lines_of_one_request_sent_in_parallel_get_distinct_ranks_under_one_number()
    {
        var site = (await NewSiteAsync()).Id;
        var group = Guid.NewGuid();

        var results = await Task.WhenAll(Enumerable.Range(1, 8).Select(index => Chef.PushAsync(SyncLine(site, group, value: index))));
        var found = await (await Chef.GetAsync($"{RequestsUrl(site)}?sort=number")).JsonAsync();

        Assert.Multiple(() =>
        {
            Assert.That(results.Select(result => result[0].Status()), Is.All.EqualTo("applied"));
            Assert.That(
                found.GetProperty("items").EnumerateArray().Select(item => item.Number()),
                Is.EqualTo(new[] { "DEM-001" }.Concat(Enumerable.Range(2, 7).Select(rank => $"DEM-001/{rank:00}"))));
        });
    }

    [Test]
    public async Task Someone_else_cannot_add_a_line_to_a_request()
    {
        var site = (await NewSiteAsync()).Id;
        var group = Guid.NewGuid();
        await Chef.PushAsync(SyncLine(site, group));

        var intruder = await Equipe.PushAsync(SyncLine(site, group));

        Assert.Multiple(async () =>
        {
            Assert.That(intruder[0].Status(), Is.EqualTo("rejected"));
            Assert.That(await Factory.CountRequestsAsync(site), Is.EqualTo(1));
        });
    }
}
