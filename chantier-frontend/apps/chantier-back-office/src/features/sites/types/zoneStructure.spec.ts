import {
  defaultLevels,
  isLevelValid,
  newLevel,
  parseArea,
  parseCount,
  parseElevation,
  structureZoneCount,
  toStructureRequest,
} from "./zoneStructure";

describe("structureZoneCount", () => {
  it("6 étages × 4 appartements × 3 chambres", () => {
    expect(structureZoneCount([6, 4, 3])).toBe(6 + 24 + 72);
  });

  it("s'arrête au-delà du maximum", () => {
    expect(structureZoneCount([100, 20])).toBeGreaterThan(1000);
  });
});

describe("saisies", () => {
  it("nombre de 1 à 200", () => {
    expect(parseCount("6")).toBe(6);
    expect(parseCount("0")).toBeNull();
    expect(parseCount("201")).toBeNull();
    expect(parseCount("")).toBeNull();
  });

  it("superficie : virgule ou point, 2 décimales, positive", () => {
    expect(parseArea("85,5")).toBe(85.5);
    expect(parseArea("14.25")).toBe(14.25);
    expect(parseArea("14.256")).toBeNull();
    expect(parseArea("0")).toBeNull();
  });

  it("cote : signe permis", () => {
    expect(parseElevation("3,2")).toBe(3.2);
    expect(parseElevation("−1,9")).toBe(-1.9);
    expect(parseElevation("abc")).toBeNull();
  });
});

describe("niveaux proposés", () => {
  it("sous un nouveau bloc : étages, appartements, chambres", () => {
    expect(defaultLevels().map((level) => level.roomType)).toEqual(["Floor", "Apartment", "Bedroom"]);
  });

  it("sous un étage : appartements puis chambres", () => {
    expect(defaultLevels({ roomType: "Floor" }).map((level) => level.roomType)).toEqual(["Apartment", "Bedroom"]);
  });

  it("sous un appartement : des chambres", () => {
    expect(defaultLevels({ roomType: "Apartment" }).map((level) => level.roomType)).toEqual(["Bedroom"]);
  });
});

describe("requête", () => {
  it("un niveau invalide est refusé avant l'envoi", () => {
    expect(isLevelValid({ ...newLevel("Floor", 6), area: "abc" })).toBe(false);
    expect(isLevelValid(newLevel("Floor", 6))).toBe(true);
  });

  it("sous un bloc : nom du bloc et niveaux, valeurs facultatives omises", () => {
    const request = toStructureRequest("c-1", [{ ...newLevel("Floor", 6), elevationStep: "3,2" }, { ...newLevel("Apartment", 4), area: "85,5" }], { block: " Bloc A " });
    expect(request).toEqual({
      clientId: "c-1",
      block: "Bloc A",
      levels: [
        { roomType: "Floor", count: 6, startNumber: undefined, area: undefined, elevationStart: undefined, elevationStep: 3.2 },
        { roomType: "Apartment", count: 4, startNumber: undefined, area: 85.5, elevationStart: undefined, elevationStep: undefined },
      ],
    });
  });

  it("sous une zone : le parent seul", () => {
    const request = toStructureRequest("c-2", [newLevel("Bedroom", 1)], { parentId: "z-1" });
    expect(request.parentId).toBe("z-1");
    expect(request.block).toBeUndefined();
  });
});
