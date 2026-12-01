import { Button, Group, Pagination, Stack, Text } from "@mantine/core";
import { IconArrowsSplit, IconShoppingCart } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useLocation } from "react-router-dom";

import {
  useApiErrorMessage,
  useCrossSiteRequestsListQuery,
  useFollowUpGetQuery,
  useSitesListQuery,
  type MaterialRequestResponse,
} from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { BACK_OFFICE_ROUTES, requestDetailPath } from "../../../app/providers/router/navigationRoutes";
import { RequestFilters } from "../components/RequestFilters.component";
import { RequestsTable, type RequestSortColumn } from "../components/RequestsTable.component";
import { ToOrderTotals } from "../components/ToOrderTotals.component";
import { GroupOrderModalContainer } from "./GroupOrderModal.container";
import { useRequestFilters } from "./useRequestFilters";
import { useRequestRowActions } from "./useRequestRowActions";

/** Une commande groupée porte sur 50 demandes au plus (une page). */
export const ORDER_GROUP_LIMIT = 50;

const NONE: ReadonlyMap<string, MaterialRequestResponse> = new Map();

/**
 * Onglet « À commander » (CA-MAT-005.1) : demandes validées de tous les chantiers affectés, urgence puis date de besoin, avec
 * les totaux par produit et par unité du chantier choisi. « Commander » ouvre le formulaire de commande ; plusieurs demandes
 * cochées se commandent ensemble chez un même fournisseur. Le montant n'est jamais calculé ici (le serveur le renvoie, et
 * seulement avec `Prices.View`). Sans `Orders.Create` : lecture seule, sans totaux.
 */
export const ToOrderContainer = () => {
  const { t } = useTranslation(["materials", "common"]);
  const location = useLocation();
  const { describe } = useApiErrorMessage();
  const { can } = usePermissions();
  const { state, query, update, params, hasFilters } = useRequestFilters();
  const { actionsFor, dialog } = useRequestRowActions();
  // La sélection reste valable d'une page à l'autre, mais pas d'un filtre à l'autre.
  const scope = [...params.entries()].filter(([key]) => key !== "page" && key !== "view").map(([key, value]) => `${key}=${value}`).join("&");
  const [selection, setSelection] = useState({ scope, chosen: NONE });
  const chosen = selection.scope === scope ? selection.chosen : NONE;
  /** Demandes à commander ensemble : chez un seul fournisseur, ou réparties chez les fournisseurs habituels. */
  const [grouping, setGrouping] = useState<{ requests: MaterialRequestResponse[]; bySupplier: boolean } | null>(null);
  const canOrder = can("Orders.Create");

  const select = (requests: readonly MaterialRequestResponse[], checked: boolean) => {
    const next = new Map(chosen);
    for (const request of requests) {
      if (!checked) next.delete(request.id);
      else if (next.size < ORDER_GROUP_LIMIT) next.set(request.id, request);
    }
    setSelection({ scope, chosen: next });
  };

  // Les demandes commandées quittent la sélection ; les refusées restent cochées.
  const unselectOrdered = (requestIds: string[]) =>
    select([...chosen.values()].filter((request) => requestIds.includes(request.id)), false);

  const { data, isLoading, isError, error, refetch } = useCrossSiteRequestsListQuery(query);
  const totalPages = data ? Math.max(1, Math.ceil(data.totalCount / data.pageSize)) : 1;

  // Les totaux sont ceux d'un chantier (route de suivi) : le chantier filtré, ou le seul chantier de l'utilisateur.
  const sites = useSitesListQuery({ pageSize: 200 });
  const activeSites = (sites.data?.items ?? []).filter((site) => site.archivedAt === null);
  const totalsSiteId = state.siteId !== "" ? state.siteId : activeSites.length === 1 ? (activeSites[0]?.id ?? "") : "";
  const followUp = useFollowUpGetQuery({ siteId: totalsSiteId }, { skip: !canOrder || totalsSiteId === "" });

  const onSort = (column: RequestSortColumn) =>
    update({ sort: state.sort === column ? `-${column}` : state.sort === `-${column}` ? null : column });

  return (
    <Stack gap="md">
      <RequestFilters state={state} update={update} hasFilters={hasFilters} showMine />

      {!canOrder ? null : totalsSiteId === "" ? (
        sites.data ? <Text c="dimmed">{t("materials:toOrder.totalsNeedSite")}</Text> : null
      ) : followUp.isLoading ? (
        <GenericLoaderComponent />
      ) : followUp.isError ? (
        <GenericErrorComponent {...describe(followUp.error)} onRetry={() => void followUp.refetch()} />
      ) : followUp.data ? (
        <ToOrderTotals lines={followUp.data.toOrderTotals} />
      ) : null}

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}

      {data && data.items.length === 0 ? (
        <GenericEmptyComponent
          message={hasFilters ? t("materials:list.noResults") : t("materials:toOrder.empty")}
          action={
            <Button variant="default" onClick={() => void refetch()}>
              {t("common:actions.refresh")}
            </Button>
          }
        />
      ) : null}

      {chosen.size > 0 ? (
        <Group className="selection-bar" p="sm">
          <Text role="status">{t("materials:list.selection", { count: chosen.size })}</Text>
          <Button leftSection={<IconShoppingCart size={16} aria-hidden />} onClick={() => setGrouping({ requests: [...chosen.values()], bySupplier: false })}>
            {t("materials:toOrder.group.open")}
          </Button>
          {chosen.size > 1 ? (
            <Button
              variant="light"
              leftSection={<IconArrowsSplit size={16} aria-hidden />}
              onClick={() => setGrouping({ requests: [...chosen.values()], bySupplier: true })}
            >
              {t("materials:toOrder.split.open")}
            </Button>
          ) : null}
          <Button variant="default" onClick={() => setSelection({ scope, chosen: NONE })}>
            {t("materials:toOrder.group.clear")}
          </Button>
          {chosen.size >= ORDER_GROUP_LIMIT ? (
            <Text size="sm" c="orange.9">
              {t("materials:toOrder.group.limit")}
            </Text>
          ) : null}
        </Group>
      ) : null}

      {data && data.items.length > 0 ? (
        <>
          <RequestsTable
            requests={data.items}
            showSite={state.siteId === ""}
            sort={state.sort}
            onSort={onSort}
            detailHref={(request) => requestDetailPath(BACK_OFFICE_ROUTES.MATERIAL_REQUESTS, request.siteId, request.id, location.search)}
            selection={
              canOrder
                ? {
                    selectedIds: new Set(chosen.keys()),
                    limit: ORDER_GROUP_LIMIT,
                    onToggle: (request) => select([request], !chosen.has(request.id)),
                    onSelect: select,
                  }
                : undefined
            }
            actionsLabel={t("materials:detail.actions")}
            renderActions={actionsFor(data.items)}
          />
          <Group justify="space-between">
            <Text size="sm" c="dimmed">
              {t("common:pagination.total", { count: data.totalCount })}
            </Text>
            {totalPages > 1 ? (
              <Pagination
                total={totalPages}
                value={state.page}
                onChange={(value) => update({ page: value > 1 ? String(value) : null })}
                getControlProps={(control) => ({
                  "aria-label": control === "previous" ? t("common:actions.previous") : control === "next" ? t("common:actions.next") : undefined,
                })}
                getItemProps={(item) => ({ "aria-label": t("common:pagination.page", { page: item, total: totalPages }) })}
              />
            ) : null}
          </Group>
        </>
      ) : null}

      {dialog}
      {grouping ? <GroupOrderModalContainer {...grouping} onOrdered={unselectOrdered} onClose={() => setGrouping(null)} /> : null}
    </Stack>
  );
};
