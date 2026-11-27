import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { TradesBrowserContainer } from "../containers/TradesBrowser.container";

/** Page « Métiers » (route `/team/trades`). */
const TradesSection = () => {
  const { t } = useTranslation("team");

  return (
    <Stack gap="md">
      <title>{t("trades.title")}</title>
      <Title order={1}>{t("trades.title")}</Title>
      <TradesBrowserContainer />
    </Stack>
  );
};

export default TradesSection;
