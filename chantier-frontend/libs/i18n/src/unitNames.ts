import { createContext, useContext } from "react";

/** Une unité de mesure telle que tenue par le serveur (ADR 0028) : seuls ses libellés et son état changent. */
export interface UnitName {
  code: string;
  nameFr: string;
  nameAr: string | null;
  symbolFr: string;
  symbolAr: string | null;
  isActive: boolean;
}

/** Liste des unités, fournie par l'application. Vide : libellés embarqués, toutes les unités proposées. */
export const UnitNamesContext = createContext<readonly UnitName[]>([]);

export const useUnitNames = () => useContext(UnitNamesContext);

/**
 * Libellés semés par le serveur (`UnitDefaults`). Tant qu'un libellé reste celui-là, l'application garde sa traduction,
 * qui connaît les pluriels (« 2 sacs », « كيسان ») ; un libellé modifié par l'administration s'affiche tel quel.
 */
const SEEDED: Record<string, readonly [nameFr: string, nameAr: string, symbolFr: string, symbolAr: string]> = {
  u: ["Pièce", "قطعة", "u", "قطعة"],
  ml: ["Mètre linéaire", "متر طولي", "ml", "م.ط"],
  m2: ["Mètre carré", "متر مربع", "m²", "م²"],
  m3: ["Mètre cube", "متر مكعب", "m³", "م³"],
  kg: ["Kilogramme", "كيلوغرام", "kg", "كغ"],
  t: ["Tonne", "طن", "T", "طن"],
  sac: ["Sac", "كيس", "sac", "كيس"],
  l: ["Litre", "لتر", "L", "لتر"],
  h: ["Heure", "ساعة", "h", "ساعة"],
  j: ["Jour", "يوم", "j", "يوم"],
  pj: ["Personne-jour", "يوم عمل", "pers·j", "يوم عمل"],
  ft: ["Forfait", "جزافي", "forfait", "جزافي"],
};

const pick = (isArabic: boolean, fr: string, ar: string | null) => (isArabic && ar ? ar : fr);

/** Symbole modifié de l'unité dans la langue, ou `null` s'il est resté celui d'origine. */
export const customUnitSymbol = (units: readonly UnitName[], code: string, isArabic: boolean): string | null => {
  const unit = units.find((candidate) => candidate.code === code);
  if (!unit) return null;
  const symbol = pick(isArabic, unit.symbolFr, unit.symbolAr);
  const seeded = SEEDED[code];
  return seeded && symbol === pick(isArabic, seeded[2], seeded[3]) ? null : symbol;
};

/** « Nom (symbole) » si l'un des deux a été modifié, sinon `null`. */
export const customUnitName = (units: readonly UnitName[], code: string, isArabic: boolean): string | null => {
  const unit = units.find((candidate) => candidate.code === code);
  if (!unit) return null;
  const name = pick(isArabic, unit.nameFr, unit.nameAr);
  const symbol = pick(isArabic, unit.symbolFr, unit.symbolAr);
  const seeded = SEEDED[code];
  if (seeded && name === pick(isArabic, seeded[0], seeded[1]) && symbol === pick(isArabic, seeded[2], seeded[3])) return null;
  return name.localeCompare(symbol, undefined, { sensitivity: "base" }) === 0 ? name : `${name} (${symbol})`;
};

/**
 * Unités à proposer à la saisie : une unité désactivée disparaît, sauf si elle est déjà choisie (`keep`). Les quantités
 * existantes restent affichées.
 */
export const useSelectableUnits = () => {
  const units = useUnitNames();
  return <Code extends string>(codes: readonly Code[], keep: readonly (string | null | undefined)[] = []): Code[] =>
    codes.filter((code) => keep.includes(code) || units.find((unit) => unit.code === code)?.isActive !== false);
};
