import { customUnitName, customUnitSymbol, type UnitName } from "./unitNames";

const SAC: UnitName = { code: "sac", nameFr: "Sac", nameAr: "كيس", symbolFr: "sac", symbolAr: "كيس", isActive: true };

describe("libellés d'unités modifiables", () => {
  it("garde la traduction de l'application (pluriels) tant que le libellé est celui d'origine", () => {
    expect(customUnitSymbol([SAC], "sac", false)).toBeNull();
    expect(customUnitName([SAC], "sac", true)).toBeNull();
    expect(customUnitSymbol([], "sac", false)).toBeNull();
  });

  it("affiche le libellé modifié par l'administration, dans la langue", () => {
    const renamed: UnitName = { ...SAC, nameFr: "Sac de 50 kg", symbolFr: "sac50", symbolAr: null };
    expect(customUnitSymbol([renamed], "sac", false)).toBe("sac50");
    // Sans symbole arabe, le français sert.
    expect(customUnitSymbol([renamed], "sac", true)).toBe("sac50");
    expect(customUnitName([renamed], "sac", false)).toBe("Sac de 50 kg (sac50)");
  });
});
