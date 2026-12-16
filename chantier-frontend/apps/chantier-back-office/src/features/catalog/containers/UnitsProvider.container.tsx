import type { ReactNode } from "react";

import { useUnitsListQuery } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { UnitNamesContext, type UnitName } from "@chantier-frontend/i18n";

const NONE: readonly UnitName[] = [];

/** Rend les libellés et l'état des unités tenus par le serveur disponibles à toutes les quantités et listes de saisie. */
export const UnitsProviderContainer = ({ children }: { children: ReactNode }) => {
  const { can } = usePermissions();
  const { data } = useUnitsListQuery({ includeInactive: true }, { skip: !can(PERMISSIONS_RESOURCES.UNITS, "View") });

  return <UnitNamesContext.Provider value={data?.items ?? NONE}>{children}</UnitNamesContext.Provider>;
};
