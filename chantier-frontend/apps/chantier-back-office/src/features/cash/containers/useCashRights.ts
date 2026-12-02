import { usePermissions } from "@chantier-frontend/authentication";
import { selectUserAuthState, useAppChantierSelector } from "@chantier-frontend/state-store";
import type { CashBoxResponse } from "@chantier-frontend/api-core";

import { isHolderOf } from "../types/cashTypes";

/**
 * Ce que l'utilisateur peut faire sur une caisse : sert à ne pas afficher une action interdite (le serveur refuse de toute façon,
 * et une caisse qu'on n'a pas le droit de voir est « introuvable »). Le titulaire est celui qui détient la caisse ET a `CashBoxes.Use`.
 */
export const useCashRights = () => {
  const { can } = usePermissions();
  const { userId } = useAppChantierSelector(selectUserAuthState);
  const canUse = can("CashBoxes.Use");
  const canManage = can("CashBoxes.Manage");

  return {
    userId,
    canUse,
    canManage,
    canControl: can("CashExpenses.Control"),
    /** Direction : alimente, annule une alimentation, règle le seuil, ouvre. */
    canFund: (box: Pick<CashBoxResponse, "holderUserId" | "status">): boolean => canManage && box.status === "Open" && box.holderUserId !== userId,
    isHolder: (box: Pick<CashBoxResponse, "holderUserId">): boolean => isHolderOf(box, userId, canUse),
  };
};
