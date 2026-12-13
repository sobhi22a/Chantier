import type { ZoneResponse } from "@chantier-frontend/api-core";
import { buildZoneLabelParts, ROOM_TYPES, ZONE_LABEL_SEPARATOR, type ZoneLabelTexts } from "@chantier-frontend/i18n";

export interface ZoneBlockGroup {
  block: string;
  /** Dans l'ordre de lecture d'un arbre : une zone, puis son contenu, puis la suivante. */
  zones: ZoneResponse[];
}

/** Sans local, puis les types de départ dans leur ordre, les types ajoutés, et « Autre » en dernier. */
const roomTypeRank = (zone: ZoneResponse): number => {
  if (!zone.roomType) return -1;
  const rank = (ROOM_TYPES as readonly string[]).indexOf(zone.roomType);
  return rank === -1 ? ROOM_TYPES.indexOf("Other") - 0.5 : rank;
};

/** Tri d'affichage : du plus bas au plus haut (une zone sans cote en premier), puis type de local, numéro, libellé (CA-009.2). */
export const compareZones = (a: ZoneResponse, b: ZoneResponse): number => {
  const elevationA = a.elevation ?? Number.NEGATIVE_INFINITY;
  const elevationB = b.elevation ?? Number.NEGATIVE_INFINITY;
  if (elevationA !== elevationB) return elevationA < elevationB ? -1 : 1;
  return (
    roomTypeRank(a) - roomTypeRank(b) ||
    (a.roomType ?? "").localeCompare(b.roomType ?? "") ||
    (a.roomNumber ?? 0) - (b.roomNumber ?? 0) ||
    (a.roomLabel ?? "").localeCompare(b.roomLabel ?? "")
  );
};

/**
 * Ordre de lecture d'un arbre de zones : chaque zone suit son parent (une zone sans parent présent reste au premier niveau),
 * frères triés par `compareZones`. Sans hiérarchie, c'est le tri à plat.
 */
export const orderZonesAsTree = (zones: readonly ZoneResponse[]): ZoneResponse[] => {
  const ids = new Set(zones.map((zone) => zone.id));
  const children = new Map<string | null, ZoneResponse[]>();
  for (const zone of zones) {
    const key = zone.parentId && ids.has(zone.parentId) ? zone.parentId : null;
    children.set(key, [...(children.get(key) ?? []), zone]);
  }
  const ordered: ZoneResponse[] = [];
  const visit = (parent: string | null) => {
    for (const zone of [...(children.get(parent) ?? [])].sort(compareZones)) {
      ordered.push(zone);
      visit(zone.id);
    }
  };
  visit(null);
  return ordered;
};

/** Zones qui contiennent `zone`, de la plus haute à la plus proche (le bloc lui-même compris s'il est dans la liste). */
export const ancestorsOf = (zone: ZoneResponse, byId: ReadonlyMap<string, ZoneResponse>): ZoneResponse[] => {
  const path: ZoneResponse[] = [];
  let current = zone.parentId ? byId.get(zone.parentId) : undefined;
  while (current && path.length < 16) {
    path.unshift(current);
    current = current.parentId ? byId.get(current.parentId) : undefined;
  }
  return path;
};

/** Regroupe les zones par bloc (ordre naturel : « Bloc 2 » avant « Bloc 10 »), chaque bloc en ordre d'arbre (`orderZonesAsTree`). */
export const groupZonesByBlock = (zones: readonly ZoneResponse[]): ZoneBlockGroup[] => {
  const byBlock = new Map<string, ZoneResponse[]>();
  for (const zone of zones) {
    byBlock.set(zone.block, [...(byBlock.get(zone.block) ?? []), zone]);
  }
  return [...byBlock.entries()]
    .sort(([a], [b]) => a.localeCompare(b, "fr", { numeric: true }))
    .map(([block, items]) => ({ block, zones: orderZonesAsTree(items) }));
};

/** Séparateur entre les niveaux d'un chemin de zone : `Étage 04 › Appartement 02 › Chambre 01`. */
export const ZONE_PATH_SEPARATOR = " › ";

/**
 * Libellé complet d'une zone dans un arbre : `Bloc A · +9,60 m · Étage 04 › Appartement 02 › Chambre 01` (les étages et
 * appartements qui la contiennent y figurent, sinon deux chambres de même numéro ne se distinguent pas).
 */
export const formatZonePath = (zone: ZoneResponse, byId: ReadonlyMap<string, ZoneResponse>, texts: ZoneLabelTexts): string => {
  const { block, elevation } = buildZoneLabelParts(zone, texts);
  const path = [...ancestorsOf(zone, byId), zone]
    .map((item) => buildZoneLabelParts(item, texts).room)
    .filter((room): room is string => Boolean(room))
    .join(ZONE_PATH_SEPARATOR);
  return [block, elevation, path].filter((part): part is string => Boolean(part)).join(ZONE_LABEL_SEPARATOR);
};
