import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { SitesBrowserContainer } from "../containers/SitesBrowser.container";

/** Page « Mes chantiers » (route `/sites`). */
const SitesBrowserSection = () => {
  const { t } = useTranslation("sites");

  return (
    <PageShell title={t("list.title")}>
      <SitesBrowserContainer />
    </PageShell>
  );
};

export default SitesBrowserSection;
