import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { UnitRatesBrowserContainer } from "../containers/UnitRatesBrowser.container";

/** « Unités et prix » (route `/team/unit-prices`). */
const UnitRatesSection = () => {
  const { t } = useTranslation("team");

  return (
    <PageShell title={t("unitRates.title")} description={t("unitRates.help")}>
      <UnitRatesBrowserContainer />
    </PageShell>
  );
};

export default UnitRatesSection;
