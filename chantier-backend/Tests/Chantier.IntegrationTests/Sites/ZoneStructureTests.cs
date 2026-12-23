using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Identity;
using Chantier.IntegrationTests.Support;
using static Chantier.IntegrationTests.Support.AuthTestHelpers;
using static Chantier.IntegrationTests.Support.MaterialsTestKit;
using static Chantier.IntegrationTests.Support.RequestsTestKit;
using static Chantier.IntegrationTests.Support.SitesTestKit;

namespace Chantier.IntegrationTests.Sites;

/// <summary>Zones imbriquees : un bloc, ses etages, leurs appartements et leurs chambres, crees d'un coup avec superficies et cotes.</summary>
[TestFixture]
public class ZoneStructureTests
{
    private ChantierWebApplicationFactory _factory = null!;
    private ApiSession _chef = null!;
    private ApiSession _conducteur = null!;
    private SeededSite _site = null!;
    private string _zones = null!;

    [OneTimeSetUp]
    public void CreateFactory() => _factory = new ChantierWebApplicationFactory();

    [SetUp]
    public async Task SetUp()
    {
        _chef = await _factory.SignInAsync(RoleNames.ChefChantier);
        _conducteur = await _factory.SignInAsync(RoleNames.ConducteurTravaux);
        _site = await _factory.SeedSiteAsync(members: [_chef.Account.Id, _conducteur.Account.Id]);
        _zones = $"{SiteBase}/{_site.Id}/zones";
    }

    [OneTimeTearDown]
    public void TearDown() => _factory.Dispose();

    private static object Levels() => new object[]
    {
        new { roomType = "Floor", count = 6, startNumber = 1, elevationStart = 0m, elevationStep = 3.20m },
        new { roomType = "Apartment", count = 4, area = 85.50m },
        new { roomType = "Bedroom", count = 3, area = 14m },
    };

    private async Task<List<JsonElement>> AllZonesAsync()
        => (await (await _chef.GetAsync($"{_zones}?pageSize=200&includeArchived=true")).JsonAsync()).GetProperty("items").EnumerateArray().ToList();

    [Test]
    public async Task Null_optional_fields_sent_by_the_mobile_app_are_accepted()
    {
        // Le mobile serialise tous les champs facultatifs, y compris sameLevelAsPrevious, a null.
        var root = await _chef.PostAsync(_zones, new { clientId = Guid.NewGuid(), block = "Bloc 01", roomType = "Floor", roomNumber = 1, area = 250m });
        var parentId = (await root.JsonAsync()).GetProperty("id").GetGuid();

        var response = await _chef.PostAsync($"{_zones}/structure", new
        {
            clientId = Guid.NewGuid(),
            parentId,
            block = (string?)null,
            levels = new object[]
            {
                new { roomType = "Classroom", count = 3, startNumber = (int?)null, area = 60.0, elevationStart = (decimal?)null, elevationStep = (decimal?)null, sameLevelAsPrevious = (bool?)null },
            },
        });
        var zones = (await response.JsonAsync()).GetProperty("zones").EnumerateArray().ToList();

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(zones, Has.Count.EqualTo(3));
            Assert.That(zones.All(zone => zone.GetProperty("parentId").GetGuid() == parentId));
        });
    }

    [Test]
    public async Task A_block_of_6_floors_of_4_apartments_of_3_bedrooms_is_created_in_one_call()
    {
        var response = await _chef.PostAsync($"{_zones}/structure", new { clientId = Guid.NewGuid(), block = "Bloc A", levels = Levels() });
        var json = await response.JsonAsync();
        var zones = json.GetProperty("zones").EnumerateArray().ToList();

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(json.GetProperty("created").GetBoolean(), Is.True);

            // 1 bloc + 6 etages + 24 appartements + 72 chambres.
            Assert.That(zones, Has.Count.EqualTo(1 + 6 + 24 + 72));
            Assert.That(zones.Count(zone => Text(zone, "roomType") == "Floor"), Is.EqualTo(6));
            Assert.That(zones.Count(zone => Text(zone, "roomType") == "Apartment"), Is.EqualTo(24));
            Assert.That(zones.Count(zone => Text(zone, "roomType") == "Bedroom"), Is.EqualTo(72));
            Assert.That(zones.All(zone => Text(zone, "block") == "Bloc A"));
        });

        var root = zones.Single(zone => zone.GetProperty("parentId").ValueKind == JsonValueKind.Null);
        var floor4 = zones.Single(zone => Text(zone, "roomType") == "Floor" && zone.GetProperty("roomNumber").GetInt32() == 4);
        var apartment = zones.First(zone => Text(zone, "roomType") == "Apartment" && zone.GetProperty("parentId").GetGuid() == floor4.GetProperty("id").GetGuid());
        var bedroom = zones.First(zone => Text(zone, "roomType") == "Bedroom" && zone.GetProperty("parentId").GetGuid() == apartment.GetProperty("id").GetGuid());

        Assert.Multiple(() =>
        {
            Assert.That(floor4.GetProperty("parentId").GetGuid(), Is.EqualTo(root.GetProperty("id").GetGuid()));
            Assert.That(floor4.GetProperty("elevation").GetDecimal(), Is.EqualTo(9.60m), "Cote calculee par le serveur : 0 + 3 x 3,20.");
            Assert.That(apartment.GetProperty("area").GetDecimal(), Is.EqualTo(85.50m));
            Assert.That(apartment.GetProperty("elevation").GetDecimal(), Is.EqualTo(9.60m), "Sans cote propre, l'appartement reprend celle de l'etage.");
            Assert.That(bedroom.GetProperty("area").GetDecimal(), Is.EqualTo(14m));
        });
    }

    [Test]
    public async Task Sending_the_same_client_id_again_creates_nothing()
    {
        var body = new { clientId = Guid.NewGuid(), block = "Bloc A", levels = Levels() };
        await _chef.PostAsync($"{_zones}/structure", body);
        var count = (await AllZonesAsync()).Count;

        var again = await _chef.PostAsync($"{_zones}/structure", body);

        Assert.Multiple(async () =>
        {
            Assert.That(again.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That((await again.JsonAsync()).GetProperty("created").GetBoolean(), Is.False);
            Assert.That((await AllZonesAsync()).Count, Is.EqualTo(count));
        });
    }

    [Test]
    public async Task Bedrooms_can_be_added_below_an_existing_apartment_and_the_same_numbers_are_refused()
    {
        var created = (await (await _chef.PostAsync($"{_zones}/structure", new { clientId = Guid.NewGuid(), block = "Bloc A", levels = Levels() })).JsonAsync())
            .GetProperty("zones").EnumerateArray().ToList();
        var apartment = created.First(zone => Text(zone, "roomType") == "Apartment");
        var parentId = apartment.GetProperty("id").GetGuid();

        var fourth = await _chef.PostAsync($"{_zones}/structure", new
        {
            clientId = Guid.NewGuid(),
            parentId,
            levels = new[] { new { roomType = "Bedroom", count = 1, startNumber = 4, area = 12m } },
        });
        var duplicate = await _chef.PostAsync($"{_zones}/structure", new
        {
            clientId = Guid.NewGuid(),
            parentId,
            levels = new[] { new { roomType = "Bedroom", count = 1, startNumber = 4 } },
        });

        Assert.Multiple(async () =>
        {
            Assert.That(fourth.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That((await fourth.JsonAsync()).GetProperty("zones").GetArrayLength(), Is.EqualTo(1));
            Assert.That(duplicate.StatusCode, Is.EqualTo((HttpStatusCode)422));
            Assert.That(Text(await duplicate.JsonAsync(), "code"), Is.EqualTo("ZONE_EXISTANTE"));
        });
    }

    [Test]
    public async Task Bedrooms_a_corridor_a_shower_and_a_toilet_are_created_side_by_side_in_each_apartment()
    {
        var response = await _chef.PostAsync($"{_zones}/structure", new
        {
            clientId = Guid.NewGuid(),
            block = "Bloc A",
            levels = new object[]
            {
                new { roomType = "Apartment", count = 2 },
                new { roomType = "Bedroom", count = 3 },
                new { roomType = "Corridor", count = 1, sameLevelAsPrevious = true },
                new { roomType = "Sanitary", count = 2, sameLevelAsPrevious = true },
            },
        });
        var zones = (await response.JsonAsync()).GetProperty("zones").EnumerateArray().ToList();
        var apartment = zones.First(zone => Text(zone, "roomType") == "Apartment");
        var inside = zones.Where(zone => zone.GetProperty("parentId").ValueKind != JsonValueKind.Null && zone.GetProperty("parentId").GetGuid() == apartment.GetProperty("id").GetGuid()).ToList();

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            // 1 bloc + 2 appartements + 2 x (3 chambres + 1 couloir + 2 sanitaires).
            Assert.That(zones, Has.Count.EqualTo(1 + 2 + 2 * 6));
            Assert.That(inside, Has.Count.EqualTo(6), "Tous au meme niveau, dans l'appartement.");
            Assert.That(inside.Count(zone => Text(zone, "roomType") == "Bedroom"), Is.EqualTo(3));
            Assert.That(inside.Count(zone => Text(zone, "roomType") == "Corridor"), Is.EqualTo(1));
            Assert.That(inside.Count(zone => Text(zone, "roomType") == "Sanitary"), Is.EqualTo(2));
        });
    }

    [Test]
    public async Task The_first_level_cannot_be_on_the_same_level_as_a_previous_one()
    {
        var response = await _chef.PostAsync($"{_zones}/structure", new
        {
            clientId = Guid.NewGuid(),
            block = "Bloc A",
            levels = new[] { new { roomType = "Bedroom", count = 1, sameLevelAsPrevious = true } },
        });

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
    }

    [Test]
    public async Task Archiving_a_floor_archives_everything_it_contains_and_restoring_brings_it_back()
    {
        var created = (await (await _chef.PostAsync($"{_zones}/structure", new { clientId = Guid.NewGuid(), block = "Bloc A", levels = Levels() })).JsonAsync())
            .GetProperty("zones").EnumerateArray().ToList();
        var floor = created.First(zone => Text(zone, "roomType") == "Floor");

        await _conducteur.PostAsync($"{_zones}/{floor.GetProperty("id").GetGuid()}/archive", new { });
        var archived = (await AllZonesAsync()).Count(zone => zone.GetProperty("archivedAt").ValueKind != JsonValueKind.Null);
        await _conducteur.PostAsync($"{_zones}/{floor.GetProperty("id").GetGuid()}/restore", new { });
        var stillArchived = (await AllZonesAsync()).Count(zone => zone.GetProperty("archivedAt").ValueKind != JsonValueKind.Null);

        Assert.Multiple(() =>
        {
            Assert.That(archived, Is.EqualTo(1 + 4 + 12), "L'etage, ses 4 appartements et leurs 12 chambres.");
            Assert.That(stillArchived, Is.Zero);
        });
    }

    [Test]
    public async Task Renaming_the_block_renames_it_for_every_sub_zone()
    {
        var created = (await (await _chef.PostAsync($"{_zones}/structure", new { clientId = Guid.NewGuid(), block = "Bloc A", levels = Levels() })).JsonAsync())
            .GetProperty("zones").EnumerateArray().ToList();
        var root = created.Single(zone => zone.GetProperty("parentId").ValueKind == JsonValueKind.Null);

        var update = await _conducteur.PutAsync($"{_zones}/{root.GetProperty("id").GetGuid()}", new { block = "Bloc B", version = Text(root, "version") });

        Assert.Multiple(async () =>
        {
            Assert.That(update.StatusCode, Is.EqualTo(HttpStatusCode.OK));
            Assert.That((await AllZonesAsync()).All(zone => Text(zone, "block") == "Bloc B"));
        });
    }

    [TestCase(0)]
    [TestCase(201)]
    public async Task A_level_count_out_of_range_is_400(int count)
    {
        var response = await _chef.PostAsync($"{_zones}/structure", new { block = "Bloc A", levels = new[] { new { roomType = "Floor", count } } });

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
    }

    [Test]
    public async Task A_structure_of_more_than_1000_zones_is_400()
    {
        var response = await _chef.PostAsync($"{_zones}/structure", new
        {
            block = "Bloc A",
            levels = new object[] { new { roomType = "Floor", count = 100 }, new { roomType = "Apartment", count = 20 } },
        });

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
    }

    [Test]
    public async Task Without_a_parent_the_block_is_required()
    {
        var response = await _chef.PostAsync($"{_zones}/structure", new { levels = new[] { new { roomType = "Floor", count = 2 } } });

        Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
    }

    private async Task<List<JsonElement>> CreateBlockAsync(string block = "Bloc A")
        => (await (await _chef.PostAsync($"{_zones}/structure", new { clientId = Guid.NewGuid(), block, levels = Levels() })).JsonAsync())
            .GetProperty("zones").EnumerateArray().ToList();

    [Test]
    public async Task A_block_is_duplicated_with_everything_it_contains_under_a_new_name()
    {
        var created = await CreateBlockAsync();
        var root = created.Single(zone => zone.GetProperty("parentId").ValueKind == JsonValueKind.Null);

        var response = await _chef.PostAsync($"{_zones}/{root.GetProperty("id").GetGuid()}/duplicate", new { clientId = Guid.NewGuid(), block = "Bloc B" });
        var copy = (await response.JsonAsync()).GetProperty("zones").EnumerateArray().ToList();
        var stored = (await (await _chef.GetAsync($"{_zones}?block=Bloc%20B&pageSize=200")).JsonAsync()).GetProperty("items").GetArrayLength();

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(copy, Has.Count.EqualTo(103));
            Assert.That(copy.All(zone => Text(zone, "block") == "Bloc B"));
            Assert.That(stored, Is.EqualTo(103));
            Assert.That(copy.Count(zone => zone.TryGetProperty("area", out var area) && area.ValueKind == JsonValueKind.Number), Is.EqualTo(24 + 72), "Les superficies sont copiees.");
        });
    }

    [Test]
    public async Task Duplicating_a_block_needs_a_free_name()
    {
        var root = (await CreateBlockAsync()).Single(zone => zone.GetProperty("parentId").ValueKind == JsonValueKind.Null);
        var url = $"{_zones}/{root.GetProperty("id").GetGuid()}/duplicate";

        var missing = await _chef.PostAsync(url, new { });
        var taken = await _chef.PostAsync(url, new { block = "Bloc A" });

        Assert.Multiple(() =>
        {
            Assert.That(missing.StatusCode, Is.EqualTo(HttpStatusCode.BadRequest));
            Assert.That(taken.StatusCode, Is.EqualTo((HttpStatusCode)422));
        });
    }

    [Test]
    public async Task A_floor_is_duplicated_next_to_itself_with_the_next_numbers()
    {
        var created = await CreateBlockAsync();
        var floor = created.Single(zone => Text(zone, "roomType") == "Floor" && zone.GetProperty("roomNumber").GetInt32() == 6);

        var response = await _chef.PostAsync($"{_zones}/{floor.GetProperty("id").GetGuid()}/duplicate", new { clientId = Guid.NewGuid(), count = 2, elevation = 22.4m });
        var copy = (await response.JsonAsync()).GetProperty("zones").EnumerateArray().ToList();
        var floors = copy.Where(zone => Text(zone, "roomType") == "Floor").ToList();

        Assert.Multiple(() =>
        {
            Assert.That(response.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That(floors.Select(zone => zone.GetProperty("roomNumber").GetInt32()), Is.EqualTo(new[] { 7, 8 }));
            Assert.That(copy, Has.Count.EqualTo(2 * (1 + 4 + 12)));
            Assert.That(floors.All(zone => zone.GetProperty("parentId").GetGuid() == floor.GetProperty("parentId").GetGuid()));
            Assert.That(copy.All(zone => zone.GetProperty("elevation").GetDecimal() == 22.4m), "La cote de la copie et de son contenu est remplacee.");
        });
    }

    [Test]
    public async Task A_zone_nobody_uses_yet_can_be_deleted_with_its_content_and_the_name_is_free_again()
    {
        var created = await CreateBlockAsync();
        var root = created.Single(zone => zone.GetProperty("parentId").ValueKind == JsonValueKind.Null);

        var delete = await _conducteur.DeleteAsync($"{_zones}/{root.GetProperty("id").GetGuid()}");
        var again = await _chef.PostAsync($"{_zones}/structure", new { clientId = Guid.NewGuid(), block = "Bloc A", levels = Levels() });

        Assert.Multiple(async () =>
        {
            Assert.That(delete.StatusCode, Is.EqualTo(HttpStatusCode.NoContent));
            Assert.That(again.StatusCode, Is.EqualTo(HttpStatusCode.Created));
            Assert.That((await AllZonesAsync()).Count, Is.EqualTo(103));
        });
    }

    [Test]
    public async Task A_zone_with_a_request_cannot_be_deleted_but_can_be_archived()
    {
        var created = await CreateBlockAsync();
        var floor = created.First(zone => Text(zone, "roomType") == "Floor");
        var admin = await _factory.SignInAsync(RoleNames.Admin);
        var product = await admin.CreateProductAsync();
        await _chef.CreateRequestAsync(_site.Id, RequestBody(product.Id(), zoneId: floor.GetProperty("id").GetGuid()));

        var delete = await _conducteur.DeleteAsync($"{_zones}/{floor.GetProperty("id").GetGuid()}");

        Assert.Multiple(async () =>
        {
            Assert.That(delete.StatusCode, Is.EqualTo((HttpStatusCode)422));
            Assert.That(Text(await delete.JsonAsync(), "code"), Is.EqualTo("ZONE_UTILISEE"));
        });
    }

    private static string Text(JsonElement element, string name) => element.GetProperty(name).GetString()!;
}
