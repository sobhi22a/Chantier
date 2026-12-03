import { makeZone } from "@chantier-frontend/testing";

import { ancestorsOf, groupZonesByBlock, orderZonesAsTree } from "./zoneGrouping";

describe("regroupement des zones (CA-009.2)", () => {
  it("groupe par bloc et trie les cotes du plus bas au plus haut, une zone sans cote en premier", () => {
    const zones = [
      makeZone({ id: "1", block: "Bloc 01", elevation: 10.2, roomType: null, roomNumber: null }),
      makeZone({ id: "2", block: "Bloc 01", elevation: 3.4, roomType: "Classroom", roomNumber: 2 }),
      makeZone({ id: "3", block: "Bloc 01", elevation: -1.9, roomType: null, roomNumber: null }),
      makeZone({ id: "4", block: "Bloc 01", elevation: 0, roomType: null, roomNumber: null }),
      makeZone({ id: "5", block: "Bloc 01", elevation: null, roomType: null, roomNumber: null }),
      makeZone({ id: "6", block: "Bloc 01", elevation: 3.4, roomType: "Classroom", roomNumber: 1 }),
      makeZone({ id: "7", block: "Bloc 01", elevation: 3.4, roomType: "Corridor", roomNumber: null }),
      makeZone({ id: "8", block: "Bloc 02", elevation: 0, roomType: "Canteen", roomNumber: null }),
    ];

    const groups = groupZonesByBlock(zones);

    expect(groups.map((group) => group.block)).toEqual(["Bloc 01", "Bloc 02"]);
    expect(groups[0]?.zones.map((zone) => zone.id)).toEqual(["5", "3", "4", "6", "2", "7", "1"]);
  });

  it("range les blocs dans l'ordre naturel (Bloc 2 avant Bloc 10)", () => {
    const groups = groupZonesByBlock([
      makeZone({ id: "a", block: "Bloc 10" }),
      makeZone({ id: "b", block: "Bloc 2" }),
      makeZone({ id: "c", block: "Bloc 1" }),
    ]);
    expect(groups.map((group) => group.block)).toEqual(["Bloc 1", "Bloc 2", "Bloc 10"]);
  });

  it("ne modifie pas la liste reçue", () => {
    const zones = [makeZone({ id: "x", elevation: 5 }), makeZone({ id: "y", elevation: 1 })];
    groupZonesByBlock(zones);
    expect(zones.map((zone) => zone.id)).toEqual(["x", "y"]);
  });
});

describe("orderZonesAsTree", () => {
  const zone = (id: string, parentId: string | null, over: Partial<ReturnType<typeof makeZone>> = {}) =>
    makeZone({ id, parentId, block: "Bloc A", elevation: null, roomType: null, roomNumber: null, ...over });

  it("chaque zone suit son parent, frères triés", () => {
    const root = zone("bloc", null);
    const floor2 = zone("etage-2", "bloc", { roomType: "Floor", roomNumber: 2, elevation: 6.4 });
    const floor1 = zone("etage-1", "bloc", { roomType: "Floor", roomNumber: 1, elevation: 3.2 });
    const apartment = zone("appt-1", "etage-1", { roomType: "Apartment", roomNumber: 1, elevation: 3.2 });

    expect(orderZonesAsTree([apartment, floor2, root, floor1]).map((item) => item.id)).toEqual(["bloc", "etage-1", "appt-1", "etage-2"]);
  });

  it("un parent absent laisse la zone au premier niveau", () => {
    expect(orderZonesAsTree([zone("etage-1", "inconnu", { roomType: "Floor", roomNumber: 1 })]).map((item) => item.id)).toEqual(["etage-1"]);
  });

  it("le chemin des ancêtres, du plus haut au plus proche", () => {
    const root = zone("bloc", null);
    const floor = zone("etage-1", "bloc", { roomType: "Floor", roomNumber: 1 });
    const room = zone("ch-1", "etage-1", { roomType: "Bedroom", roomNumber: 1 });
    const byId = new Map([root, floor, room].map((item) => [item.id, item] as const));

    expect(ancestorsOf(room, byId).map((item) => item.id)).toEqual(["bloc", "etage-1"]);
  });
});
