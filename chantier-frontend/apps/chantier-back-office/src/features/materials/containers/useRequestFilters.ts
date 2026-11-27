import { useAuthMeQuery, type CrossSiteRequestsListApiArg, type Priority } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";

import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { BATCH_VIEWS, defaultRequestView, isRequestView, REQUEST_PRIORITIES, WORK_VIEWS, type RequestViewCode } from "../types/requestTypes";

export const REQUESTS_PAGE_SIZE = 20;
/** Les files traitées par lot (valider, commander) : une page = un lot au plus. */
export const BATCH_PAGE_SIZE = 50;

const isPriority = (value: string | null): value is Priority => REQUEST_PRIORITIES.some((priority) => priority === value);
const isDateOnly = (value: string | null): value is string => value !== null && /^\d{4}-\d{2}-\d{2}$/.test(value);

export interface RequestFilterState {
  view: RequestViewCode;
  q: string;
  siteId: string;
  priority: Priority | undefined;
  productId: string;
  zoneId: string;
  from: string | null;
  to: string | null;
  mine: boolean;
  sort: string;
  page: number;
}

/**
 * Filtres, onglet, tri et page de la liste des demandes, lus dans l'URL (lien partageable, CA-MAT-002) et convertis en
 * paramètres de `GET /requests`. Sans `view`, l'onglet est la file de travail du rôle ; une recherche sans onglet porte sur
 * tout ce qui est « À suivre ». Le chef d'équipe voit « Mes demandes » par défaut (`mine=0` pour tout voir).
 */
export const useRequestFilters = () => {
  const { params, update, page } = useUrlFilters();
  const { data: me } = useAuthMeQuery();
  const { can } = usePermissions();

  const viewParam = params.get("view");
  const priorityParam = params.get("priority");
  const fromParam = params.get("from");
  const toParam = params.get("to");
  const mineParam = params.get("mine");
  const defaultMine = me?.role === "ChefEquipe";
  const view: RequestViewCode = isRequestView(viewParam) ? viewParam : params.get("q") ? "toFollow" : defaultRequestView(can);

  const state: RequestFilterState = {
    view,
    q: params.get("q") ?? "",
    siteId: params.get("siteId") ?? "",
    priority: isPriority(priorityParam) ? priorityParam : undefined,
    productId: params.get("productId") ?? "",
    zoneId: params.get("zoneId") ?? "",
    from: isDateOnly(fromParam) ? fromParam : null,
    to: isDateOnly(toParam) ? toParam : null,
    mine: mineParam === "1" || (mineParam === null && defaultMine),
    sort: params.get("sort") ?? "",
    page,
  };

  const query: CrossSiteRequestsListApiArg = {
    view: state.view,
    siteId: state.siteId || undefined,
    priority: state.priority,
    productId: state.productId || undefined,
    // Une zone n'a de sens que dans un chantier : le filtre est ignoré sans chantier.
    zoneId: state.siteId && state.zoneId ? state.zoneId : undefined,
    from: state.from ?? undefined,
    to: state.to ?? undefined,
    q: state.q || undefined,
    mine: state.mine || undefined,
    // Files de travail : « Bloquante » puis « Urgente » en tête, puis la date de besoin (les retards d'abord).
    sort: state.sort || (WORK_VIEWS.includes(state.view) ? "priority" : undefined),
    page: state.page,
    pageSize: BATCH_VIEWS.includes(state.view) ? BATCH_PAGE_SIZE : REQUESTS_PAGE_SIZE,
  };

  const hasFilters =
    state.q !== "" || state.siteId !== "" || state.priority !== undefined || state.productId !== "" || state.zoneId !== "" || state.from !== null || state.to !== null || (state.mine && mineParam === "1");

  // Toute modification écrit l'onglet courant dans l'adresse : chercher ou changer de page ne change pas d'onglet.
  const updateInView = (changes: Record<string, string | null>) => update({ view: state.view, ...changes });

  return { state, query, update: updateInView, params, hasFilters };
};
