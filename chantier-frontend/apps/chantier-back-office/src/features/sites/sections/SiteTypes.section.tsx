import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { SiteTypesBrowserContainer } from "../containers/SiteTypesBrowser.container";

/** Page « Types d'ouvrage » (route `/site-types`). */
const SiteTypesSection = () => {
  const { t } = useTranslation("sites");

  return (
    <PageShell title={t("siteTypesAdmin.title")}>
      <SiteTypesBrowserContainer />
    </PageShell>
  );
};

export default SiteTypesSection;
