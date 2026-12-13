import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { TradesBrowserContainer } from "../containers/TradesBrowser.container";

/** Page « Métiers » (route `/team/trades`). */
const TradesSection = () => {
  const { t } = useTranslation("team");

  return (
    <PageShell title={t("trades.title")}>
      <TradesBrowserContainer />
    </PageShell>
  );
};

export default TradesSection;
