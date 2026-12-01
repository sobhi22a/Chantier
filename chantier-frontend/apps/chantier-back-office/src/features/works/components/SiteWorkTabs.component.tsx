import { Tabs } from "@mantine/core";
import { useTranslation } from "react-i18next";
import { useSearchParams } from "react-router-dom";

import { TasksContainer } from "../containers/Tasks.container";
import { WorkReportContainer } from "../containers/WorkReport.container";

export interface SiteWorkTabsProps {
  siteId: string;
  archived: boolean;
  /** Paramètres d'adresse conservés quand l'onglet change. */
  kept?: Record<string, string>;
}

/** Tâches et récapitulatif d'un chantier, en onglets (l'onglet est dans l'adresse). */
export const SiteWorkTabs = ({ siteId, archived, kept = {} }: SiteWorkTabsProps) => {
  const { t } = useTranslation("team");
  const [params, setParams] = useSearchParams();
  const tab = params.get("tab") === "report" ? "report" : "tasks";

  return (
    // Chaque onglet a ses filtres : en changer les remet à zéro.
    <Tabs
      value={tab}
      onChange={(value) => setParams(value === "report" ? { ...kept, tab: "report" } : kept, { replace: true })}
      keepMounted={false}
    >
      <Tabs.List mb="md">
        <Tabs.Tab value="tasks">{t("tasks.tabs.tasks")}</Tabs.Tab>
        <Tabs.Tab value="report">{t("tasks.tabs.report")}</Tabs.Tab>
      </Tabs.List>
      <Tabs.Panel value="tasks">
        <TasksContainer siteId={siteId} archived={archived} />
      </Tabs.Panel>
      <Tabs.Panel value="report">
        <WorkReportContainer siteId={siteId} />
      </Tabs.Panel>
    </Tabs>
  );
};
