import { Button, Group, Pagination, SegmentedControl, Stack, Text } from "@mantine/core";
import { IconArchive } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useLocation, useNavigate } from "react-router-dom";

import {
  useApiErrorMessage,
  useCrossSiteRequestsListQuery,
  useRequestsArchiveBatchMutation,
  type BatchItemResult,
  type MaterialRequestResponse,
} from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { GenericConfirmDialogComponent, GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { BACK_OFFICE_ROUTES, requestDetailPath } from "../../../app/providers/router/navigationRoutes";
import { BatchResultsModal } from "../components/BatchResultsModal.component";
import { RequestFilters } from "../components/RequestFilters.component";
import { RequestsTable, type RequestSortColumn } from "../components/RequestsTable.component";
import { DONE_VIEWS, groupBySite, isDoneView, tabOfView } from "../types/requestTypes";
import { RequestDetailDrawerContainer } from "./RequestDetailDrawer.container";
import { RequestFormModalContainer } from "./RequestFormModal.container";
import { RequestsHeaderContainer } from "./RequestsHeader.container";
import { ToApproveContainer } from "./ToApprove.container";
import { ToOrderContainer } from "./ToOrder.container";
import { useRequestFilters } from "./useRequestFilters";
import { useRequestGroupActions } from "./useRequestGroupActions";
import { useRequestRowActions } from "./useRequestRowActions";

import "../components/materials.style.scss";

export const ARCHIVE_BATCH_LIMIT = 100;

/** Une demande ouverte par adresse (`/materials/requests/:siteId/:requestId`) s'affiche dans un tiroir au-dessus de la liste. */
export interface RequestsBrowserContainerProps {
  open?: { siteId: string; requestId: string };
}

/**
 * Page unique « Demandes » (CA-MAT-002, 003, 005.1) : un onglet par étape du flux avec son compteur. « À valider » et « À
 * commander » ont leur traitement par lot ; les autres onglets partagent la même liste. Le serveur ne renvoie que les
 * chantiers affectés ; filtres, tri, page et recherche sont dans l'URL.
 */
export const RequestsBrowserContainer = ({ open }: RequestsBrowserContainerProps) => {
  const navigate = useNavigate();
  const location = useLocation();
  const { state, query, update } = useRequestFilters();
  const [creating, setCreating] = useState(false);

  const closeDrawer = () => void navigate({ pathname: BACK_OFFICE_ROUTES.MATERIAL_REQUESTS, search: location.search });

  // Une nouvelle demande est « Demandée » : si l'onglet affiché ne peut pas la montrer, on passe à « À suivre ».
  const showCreated = () => {
    if (state.view !== "toFollow" && state.view !== "toApprove") update({ view: "toFollow", sort: null });
  };

  return (
    <Stack gap="md">
      <RequestsHeaderContainer active={tabOfView(state.view)} filters={query} onCreate={() => setCreating(true)} />

      {state.view === "toApprove" ? <ToApproveContainer /> : state.view === "toOrder" ? <ToOrderContainer /> : <RequestsViewList />}

      {creating ? (
        <RequestFormModalContainer defaultSiteId={state.siteId || undefined} onSaved={showCreated} onClose={() => setCreating(false)} />
      ) : null}
      {open ? <RequestDetailDrawerContainer siteId={open.siteId} requestId={open.requestId} onClose={closeDrawer} /> : null}
    </Stack>
  );
};

/** Onglets « À suivre », « En livraison », « À réceptionner », « En retard » et « Terminées » : filtres et liste. */
const RequestsViewList = () => {
  const { t } = useTranslation(["materials", "common"]);
  const location = useLocation();
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const { state, query, update, params, hasFilters } = useRequestFilters();

  const { data, isLoading, isError, error, refetch } = useCrossSiteRequestsListQuery(query);
  const totalPages = data ? Math.max(1, Math.ceil(data.totalCount / data.pageSize)) : 1;

  // La sélection d'un lot d'archivage reste valable d'une page à l'autre, mais pas d'un filtre ni d'un onglet à l'autre.
  const filtersScope = [...params.entries()].filter(([key]) => key !== "page" && key !== "view").map(([key, value]) => `${key}=${value}`).join("&");
  const selectionScope = `${state.view}?${filtersScope}`;

  return (
    <>
      {isDoneView(state.view) ? (
        <div className="page-hero__scroll">
          <SegmentedControl
            aria-label={t("materials:list.doneViewsLabel")}
            value={state.view}
            onChange={(value) => update({ view: value, sort: null })}
            data={DONE_VIEWS.map((view) => ({ value: view, label: t(`materials:views.${view}`) }))}
          />
        </div>
      ) : null}

      <RequestFilters state={state} update={update} hasFilters={hasFilters} showMine />

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}

      {data && data.items.length === 0 ? (
        <GenericEmptyComponent
          message={hasFilters ? t("materials:list.noResults") : t("materials:list.empty")}
          action={
            <Button variant="default" onClick={() => void refetch()}>
              {t("common:actions.refresh")}
            </Button>
          }
        />
      ) : null}

      {data && data.items.length > 0 ? (
        <RequestsList
          key={selectionScope}
          requests={data.items}
          totalCount={data.totalCount}
          totalPages={totalPages}
          page={state.page}
          sort={state.sort}
          view={state.view}
          showSite={state.siteId === ""}
          search={location.search}
          canArchive={can("Requests.Archive")}
          onUpdate={update}
          onError={(error) => showNotification({ type: "error", message: getMessage(error) })}
        />
      ) : null}
    </>
  );
};

interface RequestsListProps {
  requests: readonly MaterialRequestResponse[];
  totalCount: number;
  totalPages: number;
  page: number;
  sort: string;
  view: string;
  showSite: boolean;
  search: string;
  canArchive: boolean;
  onUpdate: (changes: Record<string, string | null>) => void;
  onError: (error: unknown) => void;
}

/** Tableau, bouton de l'étape suivante, pagination et lot d'archivage (demandes terminées uniquement, 100 au plus). */
const RequestsList = ({ requests, totalCount, totalPages, page, sort, view, showSite, search, canArchive, onUpdate, onError }: RequestsListProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const { actionsFor, dialog } = useRequestRowActions();
  const groupActions = useRequestGroupActions();
  const [selected, setSelected] = useState<Map<string, MaterialRequestResponse>>(new Map());
  const [confirming, setConfirming] = useState(false);
  const [results, setResults] = useState<{ results: BatchItemResult[]; numbers: Map<string, string> } | null>(null);
  const [archiveBatch, { isLoading: isArchiving }] = useRequestsArchiveBatchMutation();

  // Archiver : seulement les demandes terminées (Refusée, Annulée, Réceptionnée) qui ne le sont pas encore.
  const canSelect = canArchive && (view === "received" || view === "closed");

  const toggle = (request: MaterialRequestResponse) =>
    setSelected((previous) => {
      const next = new Map(previous);
      if (next.has(request.id)) next.delete(request.id);
      else if (next.size < ARCHIVE_BATCH_LIMIT) next.set(request.id, request);
      return next;
    });

  const selectMany = (lines: readonly MaterialRequestResponse[], checked: boolean) =>
    setSelected((previous) => {
      const next = new Map(previous);
      for (const request of lines) {
        if (!checked) next.delete(request.id);
        else if (next.size < ARCHIVE_BATCH_LIMIT) next.set(request.id, request);
      }
      return next;
    });

  const archiveSelection = async () => {
    const chosen = [...selected.values()];
    setConfirming(false);
    const bySite = groupBySite(chosen);
    const collected: BatchItemResult[] = [];
    try {
      // Un lot par chantier : l'archivage est une route de chantier, chaque demande est tracée individuellement.
      for (const [siteId, siteRequests] of bySite) {
        const response = await archiveBatch({ siteId, requestIdsBody: { requestIds: siteRequests.map((request) => request.id) } }).unwrap();
        collected.push(...response.results);
      }
    } catch (error) {
      onError(error);
    }
    if (collected.length > 0) {
      setResults({ results: collected, numbers: new Map(chosen.map((request) => [request.id, request.number])) });
      setSelected(new Map());
    }
  };

  const onSort = (column: RequestSortColumn) => onUpdate({ sort: sort === column ? `-${column}` : sort === `-${column}` ? null : column });

  return (
    <>
      {canSelect && selected.size > 0 ? (
        <Group className="selection-bar" p="sm">
          <Text role="status">{t("materials:list.selection", { count: selected.size })}</Text>
          <Button variant="default" leftSection={<IconArchive size={16} aria-hidden />} onClick={() => setConfirming(true)}>
            {t("materials:list.archiveSelection")}
          </Button>
          <Text size="sm" c="dimmed">
            {t("materials:list.archiveLimit")}
          </Text>
        </Group>
      ) : null}

      <RequestsTable
        requests={requests}
        showSite={showSite}
        sort={sort}
        onSort={onSort}
        detailHref={(request) => requestDetailPath(BACK_OFFICE_ROUTES.MATERIAL_REQUESTS, request.siteId, request.id, search)}
        selection={
          canSelect ? { selectedIds: new Set(selected.keys()), limit: ARCHIVE_BATCH_LIMIT, onToggle: toggle, onSelect: selectMany } : undefined
        }
        actionsLabel={t("materials:detail.actions")}
        renderActions={actionsFor(requests)}
        renderGroupActions={groupActions.renderGroupActions}
      />

      <Group justify="space-between">
        <Text size="sm" c="dimmed">
          {t("common:pagination.total", { count: totalCount })}
        </Text>
        {totalPages > 1 ? (
          <Pagination
            total={totalPages}
            value={page}
            onChange={(value) => onUpdate({ page: value > 1 ? String(value) : null })}
            getControlProps={(control) => ({
              "aria-label": control === "previous" ? t("common:actions.previous") : control === "next" ? t("common:actions.next") : undefined,
            })}
            getItemProps={(item) => ({ "aria-label": t("common:pagination.page", { page: item, total: totalPages }) })}
          />
        ) : null}
      </Group>

      <GenericConfirmDialogComponent
        opened={confirming}
        title={t("materials:archive.batchTitle", { count: selected.size })}
        message={t("materials:archive.batchMessage")}
        confirmLabel={t("materials:archive.confirm")}
        loading={isArchiving}
        onConfirm={() => void archiveSelection()}
        onCancel={() => setConfirming(false)}
      />

      {results ? (
        <BatchResultsModal
          title={t("materials:archive.batchTitle", { count: results.results.length })}
          results={results.results}
          numberOf={(requestId) => results.numbers.get(requestId) ?? requestId}
          appliedLabel={t("materials:batch.archived")}
          onClose={() => setResults(null)}
        />
      ) : null}
      {dialog}
      {groupActions.dialog}
    </>
  );
};
