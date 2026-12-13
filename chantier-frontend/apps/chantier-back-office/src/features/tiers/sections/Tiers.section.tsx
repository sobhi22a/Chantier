import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { TiersBrowserContainer } from "../containers/TiersBrowser.container";

/** Page « Ouvriers et intervenants » (route `/team/workers`). */
const TiersSection = () => {
  const { t } = useTranslation("team");

  return (
    <PageShell title={t("tiers.title")}>
      <TiersBrowserContainer />
    </PageShell>
  );
};

export default TiersSection;
