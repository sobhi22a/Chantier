import { useDebouncedValue } from "@mantine/hooks";
import { useState } from "react";

import { useSiteTiersListQuery, useTiersListQuery, type SiteTierResponse } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";

const SEARCH_DEBOUNCE_MS = 300;

export type WorkerChoice = Pick<SiteTierResponse, "tierId" | "fullName" | "trades">;

/** Sans accents ni casse, comme la recherche du serveur. */
const fold = (text: string) => text.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase();

/**
 * Ouvriers proposés pour un travail : ceux du chantier, puis le reste de la liste des ouvriers (affectés d'office à
 * l'enregistrement) pour qui a le droit d'affecter. La personne choisie reste proposée pendant une recherche.
 */
export const useWorkerChoice = (siteId: string, selectedId: string, fallback?: WorkerChoice) => {
  const { can } = usePermissions();
  const canPick = can(PERMISSIONS_RESOURCES.TIERS, "View") && can(PERMISSIONS_RESOURCES.SITE_TIERS, "Update");
  const [search, setSearch] = useState("");
  const [picked, setPicked] = useState<WorkerChoice | undefined>(fallback);

  const selectedName = picked?.tierId === selectedId ? picked.fullName : undefined;
  // Le libellé de la personne choisie n'est pas une recherche.
  const term = search === selectedName ? "" : search.trim();
  const [debounced] = useDebouncedValue(term, SEARCH_DEBOUNCE_MS);

  const { data: siteData } = useSiteTiersListQuery({ siteId });
  // La recherche part au serveur : la liste des ouvriers peut être longue.
  const { data: directory } = useTiersListQuery({ q: debounced || undefined, isActive: true, pageSize: 50 }, { skip: !canPick });

  const onSite: WorkerChoice[] = siteData?.items ?? [];
  const onSiteIds = new Set(onSite.map((worker) => worker.tierId));
  const others: WorkerChoice[] = (canPick ? (directory?.items ?? []) : [])
    .filter((tier) => !onSiteIds.has(tier.id))
    .map((tier) => ({ tierId: tier.id, fullName: tier.fullName, trades: tier.trades }));

  const find = (tierId: string): WorkerChoice | undefined =>
    onSite.find((worker) => worker.tierId === tierId) ??
    others.find((worker) => worker.tierId === tierId) ??
    (picked?.tierId === tierId ? picked : undefined);

  const siteShown = onSite.filter((worker) => worker.tierId === selectedId || fold(worker.fullName).includes(fold(term)));
  const othersShown = [...others];
  const selected = find(selectedId);
  if (selected && ![...siteShown, ...othersShown].some((worker) => worker.tierId === selectedId)) {
    (onSiteIds.has(selectedId) || !canPick ? siteShown : othersShown).push(selected);
  }

  return {
    canPick,
    search,
    setSearch,
    find,
    select: (tierId: string) => setPicked(find(tierId)),
    siteWorkers: siteShown,
    otherWorkers: othersShown,
    /** La personne choisie sera affectée au chantier à l'enregistrement. */
    willBeAssigned: canPick && siteData !== undefined && selectedId !== "" && !onSiteIds.has(selectedId),
    isEmpty: siteData !== undefined && (!canPick || directory !== undefined) && term === "" && siteShown.length + othersShown.length === 0,
  };
};
