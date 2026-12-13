import type { CreateZoneStructureRequest, ZoneLevelRequest, ZoneResponse } from "@chantier-frontend/api-core";
import { ROOM_TYPES } from "@chantier-frontend/i18n";

/** Hiérarchie d'un immeuble : proposée en tête de liste. */
const LEADING_ROOM_TYPES = ["Floor", "Apartment", "Bedroom"] as const;

/**
 * Types proposés pour un niveau : tous les types de local actifs (de départ et ajoutés par l'entreprise), la hiérarchie
 * d'immeuble d'abord. « Autre » (libellé libre) n'y figure pas : un niveau créé en série n'a pas de libellé propre.
 * Sans catalogue (droit de lecture absent), les types de départ.
 */
export const structureRoomTypes = (catalog: readonly { code: string; isActive: boolean }[]): string[] => {
  const codes = catalog.length > 0 ? catalog.filter((type) => type.isActive).map((type) => type.code) : [...ROOM_TYPES];
  const usable = codes.filter((code) => code !== "Other");
  const leading = LEADING_ROOM_TYPES.filter((code) => usable.includes(code));
  return [...leading, ...usable.filter((code) => !(LEADING_ROOM_TYPES as readonly string[]).includes(code))];
};

/** Profondeurs (étage › appartement › local…) et types de zones au total : le serveur applique les mêmes limites. */
export const MAX_STRUCTURE_LEVELS = 4;
export const MAX_STRUCTURE_ENTRIES = 12;
export const MAX_STRUCTURE_ZONES = 1000;

/** Un niveau tel que saisi : tout en texte, validé à l'envoi. */
export interface LevelDraft {
  key: number;
  roomType: string;
  count: string;
  startNumber: string;
  area: string;
  elevationStart: string;
  elevationStep: string;
  /** Créé au même niveau que le niveau précédent (mêmes parents), et non à l'intérieur. */
  sameLevel: boolean;
}

let nextKey = 1;

export const newLevel = (roomType: string, count: number, sameLevel = false): LevelDraft => ({
  key: nextKey++,
  roomType,
  count: String(count),
  startNumber: "",
  area: "",
  elevationStart: "",
  elevationStep: "",
  sameLevel,
});

/** Niveaux proposés sous `parent` (`undefined` : sous un nouveau bloc). */
export const defaultLevels = (parent?: Pick<ZoneResponse, "roomType">): LevelDraft[] => {
  switch (parent?.roomType) {
    case undefined:
    case null:
      return [newLevel("Floor", 6), newLevel("Apartment", 4), newLevel("Bedroom", 3)];
    case "Floor":
      return [newLevel("Apartment", 4), newLevel("Bedroom", 3)];
    case "Apartment":
      return [newLevel("Bedroom", 3)];
    default:
      return [newLevel("Bedroom", 1)];
  }
};

const decimal = (text: string): number | null => {
  const normalized = text.trim().replace("−", "-").replace(",", ".");
  return /^-?\d+(\.\d+)?$/.test(normalized) ? Number(normalized) : null;
};

const empty = (text: string): boolean => text.trim() === "";

/** Entier de 1 à 200 (nombre de zones d'un niveau) ; `null` sinon. */
export const parseCount = (text: string): number | null => {
  const value = decimal(text);
  return value !== null && Number.isInteger(value) && value >= 1 && value <= 200 ? value : null;
};

const parseStartNumber = (text: string): number | null => {
  const value = decimal(text);
  return value !== null && Number.isInteger(value) && value >= 1 && value <= 999 ? value : null;
};

/** Superficie en m² : positive, 2 décimales au plus. */
export const parseArea = (text: string): number | null => {
  const value = decimal(text);
  return value !== null && value > 0 && value <= 100_000 && Math.round(value * 100) / 100 === value ? value : null;
};

/** Cote ou écart en mètres : signe permis, 2 décimales au plus. */
export const parseElevation = (text: string): number | null => {
  const value = decimal(text);
  return value !== null && Math.abs(value) <= 100 && Math.round(value * 100) / 100 === value ? value : null;
};

/**
 * Nombre de zones créées : 6 étages × 4 appartements × 3 chambres → 6 + 24 + 72. Des niveaux « au même niveau » forment une seule
 * profondeur : 3 chambres + 1 couloir + 1 douche dans chaque appartement = 5 zones par appartement. Dénombrement, le serveur fait foi.
 */
export const structureZoneCount = (levels: readonly { count: number; sameLevel?: boolean }[]): number => {
  const depths: number[] = [];
  for (const level of levels) {
    if (level.sameLevel && depths.length > 0) depths[depths.length - 1] += level.count;
    else depths.push(level.count);
  }
  let perParent = 1;
  let total = 0;
  for (const count of depths) {
    perParent *= count;
    total += perParent;
    if (total > MAX_STRUCTURE_ZONES) return total;
  }
  return total;
};

/** Nombre de profondeurs d'une liste de niveaux (les niveaux « au même niveau » n'en ajoutent pas). */
export const structureDepth = (levels: readonly { sameLevel?: boolean }[]): number =>
  levels.filter((level, index) => index === 0 || !level.sameLevel).length;

export const isLevelValid = (level: LevelDraft): boolean =>
  parseCount(level.count) !== null &&
  (empty(level.startNumber) || parseStartNumber(level.startNumber) !== null) &&
  (empty(level.area) || parseArea(level.area) !== null) &&
  (empty(level.elevationStart) || parseElevation(level.elevationStart) !== null) &&
  (empty(level.elevationStep) || parseElevation(level.elevationStep) !== null);

const optional = <T>(text: string, parse: (value: string) => T | null): T | undefined => (empty(text) ? undefined : (parse(text) ?? undefined));

export const toLevelRequest = (level: LevelDraft): ZoneLevelRequest => ({
  roomType: level.roomType,
  count: parseCount(level.count) ?? 1,
  startNumber: optional(level.startNumber, parseStartNumber),
  area: optional(level.area, parseArea),
  elevationStart: optional(level.elevationStart, parseElevation),
  elevationStep: optional(level.elevationStep, parseElevation),
  sameLevelAsPrevious: level.sameLevel ? true : undefined,
});

export const toStructureRequest = (
  clientId: string,
  levels: readonly LevelDraft[],
  target: { parentId: string } | { block: string },
): CreateZoneStructureRequest => ({
  clientId,
  ...("parentId" in target ? { parentId: target.parentId } : { block: target.block.trim() }),
  levels: levels.map(toLevelRequest),
});
