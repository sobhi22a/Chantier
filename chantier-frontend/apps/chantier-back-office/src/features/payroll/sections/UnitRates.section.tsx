import { Stack, Text, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { UnitRatesBrowserContainer } from "../containers/UnitRatesBrowser.container";

/** « Unités et prix » (route `/team/unit-prices`). */
const UnitRatesSection = () => {
  const { t } = useTranslation("team");

  return (
    <Stack gap="md">
      <title>{t("unitRates.title")}</title>
      <Title order={1}>{t("unitRates.title")}</Title>
      <Text>{t("unitRates.help")}</Text>
      <UnitRatesBrowserContainer />
    </Stack>
  );
};

export default UnitRatesSection;
