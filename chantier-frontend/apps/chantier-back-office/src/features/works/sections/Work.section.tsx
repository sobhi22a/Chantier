import { Select, Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";
import { useSearchParams } from "react-router-dom";

import { useApiErrorMessage, useSitesListQuery } from "@chantier-frontend/api-core";
import { pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { SiteWorkTabs } from "../components/SiteWorkTabs.component";

/** « Tâches et travail » (route `/team/work`) : choisir un chantier (dans l'adresse), puis ses tâches et leur récapitulatif. */
const WorkSection = () => {
  const { t } = useTranslation("team");
  const { language } = useLanguage();
  const { describe } = useApiErrorMessage();
  const [params, setParams] = useSearchParams();
  // Les chantiers de l'utilisateur, archivés compris : leur travail reste consultable.
  const { data, isLoading, isError, error, refetch } = useSitesListQuery({ includeArchived: true, pageSize: 100 });
  const sites = data?.items ?? [];
  const requested = params.get("siteId");
  const site = sites.find((candidate) => candidate.id === requested) ?? sites.find((candidate) => candidate.archivedAt === null) ?? sites[0];

  return (
    <Stack gap="md">
      <title>{t("work.title")}</title>
      <Title order={1}>{t("work.title")}</Title>
      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && sites.length === 0 ? <GenericEmptyComponent message={t("work.noSite")} /> : null}
      {site ? (
        <>
          <Select
            label={t("work.site")}
            searchable
            allowDeselect={false}
            maw={420}
            data={sites.map((candidate) => ({ value: candidate.id, label: pickLocalizedName(candidate, language) }))}
            value={site.id}
            onChange={(value) => value && setParams({ siteId: value }, { replace: true })}
          />
          <SiteWorkTabs key={site.id} siteId={site.id} archived={site.archivedAt !== null} kept={{ siteId: site.id }} />
        </>
      ) : null}
    </Stack>
  );
};

export default WorkSection;
