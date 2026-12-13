import { useTranslation } from "react-i18next";

import { useZoneDirectoryQuery } from "@chantier-frontend/api-core";
import { useRoomTypeName } from "@chantier-frontend/i18n";

import { formatZonePath, groupZonesByBlock } from "../../sites/types/zoneGrouping";

/**
 * Zones d'un chantier avec leur libellé complet (étages et appartements compris : `Bloc A · +9,60 m · Étage 04 › Appartement 02 ›
 * Chambre 01`), dans l'ordre d'un arbre : bloc par bloc, chaque zone suivie de son contenu.
 */
export const useZoneOptions = (siteId: string) => {
  const { t } = useTranslation(["sites", "common"]);
  const roomTypeName = useRoomTypeName();
  const { data: directory } = useZoneDirectoryQuery({ siteId });

  const all = Object.values(directory ?? {});
  const byId = new Map(all.map((zone) => [zone.id, zone] as const));
  const texts = { roomTypeName, meter: t("common:units.meter") };

  const zones = groupZonesByBlock(all)
    .flatMap((group) => group.zones)
    .map((zone) => ({ zone, value: zone.id, label: formatZonePath(zone, byId, texts) }));

  return { zones, directory: directory ?? {} };
};
