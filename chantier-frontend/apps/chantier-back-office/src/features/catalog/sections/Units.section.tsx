import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { UnitsBrowserContainer } from "../containers/UnitsBrowser.container";

/** Page « Unités de mesure » (route `/catalog/units`). */
const UnitsSection = () => {
  const { t } = useTranslation("catalog");

  return (
    <PageShell title={t("units.title")}>
      <UnitsBrowserContainer />
    </PageShell>
  );
};

export default UnitsSection;
