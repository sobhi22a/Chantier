import { Anchor, Group } from "@mantine/core";
import { IconArrowLeft } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router-dom";

import { useApiErrorMessage, useSitesGetQuery } from "@chantier-frontend/api-core";
import { pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";
import { GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { siteDetailPath } from "../../../app/providers/router/navigationRoutes";
import { PageShell } from "../../../shared/components/PageShell";
import { SiteWorkTabs } from "../components/SiteWorkTabs.component";

const SiteWork = ({ siteId }: { siteId: string }) => {
  const { t } = useTranslation("team");
  const { language } = useLanguage();
  const { describe } = useApiErrorMessage();
  const { data: site, isLoading, isError, error } = useSitesGetQuery({ siteId });

  if (isLoading) return <GenericLoaderComponent />;
  if (isError || !site) return <GenericErrorComponent {...describe(error)} />;

  const title = t("tasks.pageTitle", { name: pickLocalizedName(site, language) });

  return (
    <PageShell
      title={title}
      back={
        <Anchor component={Link} to={siteDetailPath(siteId)}>
          <Group gap={4} wrap="nowrap" component="span">
            <IconArrowLeft size={16} className="rtl-flip" aria-hidden />
            {t("tasks.backToSite")}
          </Group>
        </Anchor>
      }
    >
      <SiteWorkTabs siteId={siteId} archived={site.archivedAt !== null} />
    </PageShell>
  );
};

/** Tâches et travail des ouvriers d'un chantier (route `/sites/:siteId/work`). */
const SiteWorkSection = () => {
  const { siteId } = useParams<{ siteId: string }>();
  return siteId ? <SiteWork key={siteId} siteId={siteId} /> : null;
};

export default SiteWorkSection;
