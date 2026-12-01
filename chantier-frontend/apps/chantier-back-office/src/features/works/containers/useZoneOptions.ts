import { useTranslation } from "react-i18next";

import { useZoneDirectoryQuery, type ZoneResponse } from "@chantier-frontend/api-core";
import { formatZoneLabel, useRoomTypeName } from "@chantier-frontend/i18n";

/** Zones d'un chantier avec leur libellé complet, triées. */
export const useZoneOptions = (siteId: string) => {
  const { t } = useTranslation(["sites", "common"]);
  const roomTypeName = useRoomTypeName();
  const { data: directory } = useZoneDirectoryQuery({ siteId });

  const label = (zone: ZoneResponse): string =>
    formatZoneLabel(zone, {
      roomTypeName,
      meter: t("common:units.meter"),
    });

  const zones = Object.values(directory ?? {})
    .map((zone) => ({ zone, value: zone.id, label: label(zone) }))
    .sort((left, right) => left.label.localeCompare(right.label, undefined, { numeric: true }));

  return { zones, directory: directory ?? {} };
};
