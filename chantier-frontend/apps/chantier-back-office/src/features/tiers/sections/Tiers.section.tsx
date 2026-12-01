import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { TiersBrowserContainer } from "../containers/TiersBrowser.container";

/** Page « Ouvriers et intervenants » (route `/team/workers`). */
const TiersSection = () => {
  const { t } = useTranslation("team");

  return (
    <Stack gap="md">
      <title>{t("tiers.title")}</title>
      <Title order={1}>{t("tiers.title")}</Title>
      <TiersBrowserContainer />
    </Stack>
  );
};

export default TiersSection;
