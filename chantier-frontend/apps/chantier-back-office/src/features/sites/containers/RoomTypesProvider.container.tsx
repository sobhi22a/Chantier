import type { ReactNode } from "react";

import { useRoomTypesListQuery } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { RoomTypesContext, type RoomTypeName } from "@chantier-frontend/i18n";

const NONE: readonly RoomTypeName[] = [];

/** Rend les types de local tenus par le serveur disponibles à tous les libellés de zone. */
export const RoomTypesProviderContainer = ({ children }: { children: ReactNode }) => {
  const { can } = usePermissions();
  const { data } = useRoomTypesListQuery({ includeInactive: true }, { skip: !can(PERMISSIONS_RESOURCES.ROOM_TYPES, "View") });

  return <RoomTypesContext.Provider value={data?.items ?? NONE}>{children}</RoomTypesContext.Provider>;
};
