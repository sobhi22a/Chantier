import { Button, Group, Paper, SegmentedControl, Stack, Title, VisuallyHidden } from "@mantine/core";
import { IconPlus } from "@tabler/icons-react";
import { useEffect, useRef } from "react";
import { useTranslation } from "react-i18next";
import { useLocation, useNavigate } from "react-router-dom";

import { useAuthMeQuery, useCrossSiteRequestsListQuery, type CrossSiteRequestsListApiArg } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { Ltr } from "@chantier-frontend/i18n";

import { BACK_OFFICE_ROUTES } from "../../../app/providers/router/navigationRoutes";
import { REQUEST_TABS, viewOfTab, type RequestTab, type RequestViewCode } from "../types/requestTypes";

import "../components/materials.style.scss";

/** Filtres conservés d'un onglet de demandes à l'autre ; vers ou depuis les bons de livraison, seul le chantier suit. */
const SHARED_FILTERS = ["siteId", "priority", "productId", "zoneId", "from", "to", "q", "mine"] as const;

/** Compteur d'un onglet : le total de la vue du serveur avec les mêmes filtres que la liste (rien n'est additionné ici). */
const useViewCount = (view: RequestViewCode, filters: CrossSiteRequestsListApiArg, skip: boolean): number | undefined =>
  useCrossSiteRequestsListQuery({ ...filters, view, sort: undefined, page: 1, pageSize: 1 }, { skip }).data?.totalCount;

export interface RequestsHeaderContainerProps {
  active: RequestTab;
  /** Filtres de la liste affichée ; absents sur les bons de livraison, dont les filtres ne sont pas ceux des demandes. */
  filters?: CrossSiteRequestsListApiArg;
  /** « Nouvelle demande » (onglets de demandes seulement). */
  onCreate?: () => void;
}

/**
 * En-tête de la page unique « Demandes » : titre, création et un onglet par étape du flux avec son compteur. Un onglet est une
 * adresse (`?view=` ou `/materials/deliveries`) : le lien se partage et le retour arrière reste fidèle.
 */
export const RequestsHeaderContainer = ({ active, filters, onCreate }: RequestsHeaderContainerProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const navigate = useNavigate();
  const location = useLocation();
  const { can } = usePermissions();
  const { data: me } = useAuthMeQuery();
  const canSeeRequests = can("Requests.View");
  const canSeeDeliveries = can("Deliveries.View");

  const countFilters: CrossSiteRequestsListApiArg = filters ?? {
    siteId: new URLSearchParams(location.search).get("siteId") ?? undefined,
    mine: me?.role === "ChefEquipe" || undefined,
  };
  const counts: Partial<Record<RequestTab, number | undefined>> = {
    toApprove: useViewCount("toApprove", countFilters, !canSeeRequests),
    toOrder: useViewCount("toOrder", countFilters, !canSeeRequests),
    expected: useViewCount("expected", countFilters, !canSeeRequests),
    toReceive: useViewCount("toReceive", countFilters, !canSeeRequests),
    late: useViewCount("late", countFilters, !canSeeRequests),
  };

  const tabs = REQUEST_TABS.filter((tab) => (tab === "deliveries" ? canSeeDeliveries : canSeeRequests));

  // Sur téléphone les onglets défilent : l'onglet ouvert reste visible. Seule la barre défile, jamais la page.
  const scroller = useRef<HTMLDivElement>(null);
  const countsKey = Object.values(counts).join("|");
  useEffect(() => {
    const bar = scroller.current;
    const current = bar?.querySelector("[data-active]");
    if (!bar || !current) return;
    const outer = bar.getBoundingClientRect();
    const inner = current.getBoundingClientRect();
    bar.scrollBy?.({ left: inner.left + inner.width / 2 - (outer.left + outer.width / 2) });
  }, [active, countsKey]);

  const open = (value: string) => {
    const tab = tabs.find((candidate) => candidate === value);
    if (!tab) return;
    const current = new URLSearchParams(location.search);
    const next = new URLSearchParams();
    for (const key of tab === "deliveries" || active === "deliveries" ? (["siteId"] as const) : SHARED_FILTERS) {
      const kept = current.get(key);
      if (kept !== null) next.set(key, kept);
    }
    if (tab !== "deliveries") next.set("view", viewOfTab(tab));
    const search = next.toString();
    void navigate({
      pathname: tab === "deliveries" ? BACK_OFFICE_ROUTES.MATERIAL_DELIVERIES : BACK_OFFICE_ROUTES.MATERIAL_REQUESTS,
      search: search ? `?${search}` : "",
    });
  };

  return (
    <Paper radius="lg" p="xl" className="page-hero">
      <Stack gap="lg">
        <Group justify="flex-end" wrap="wrap">
          <VisuallyHidden>
            <Title order={1}>{t("materials:list.title")}</Title>
          </VisuallyHidden>
          {onCreate && can("Requests.Create") ? (
            <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={onCreate}>
              {t("materials:list.create")}
            </Button>
          ) : null}
        </Group>
        <div className="page-hero__scroll" ref={scroller}>
          <SegmentedControl
            className="page-hero__views"
            color="primary"
            aria-label={t("materials:list.viewsLabel")}
            value={active}
            onChange={open}
            data={tabs.map((tab) => {
              const count = counts[tab];
              return {
                value: tab,
                label: (
                  <>
                    {t(`materials:views.${tab}`)}
                    {count !== undefined ? (
                      <>
                        {" "}
                        <span className="page-hero__count" data-alert={(tab === "late" && count > 0) || undefined}>
                          <Ltr>{count}</Ltr>
                        </span>
                      </>
                    ) : null}
                  </>
                ),
              };
            })}
          />
        </div>
      </Stack>
    </Paper>
  );
};
