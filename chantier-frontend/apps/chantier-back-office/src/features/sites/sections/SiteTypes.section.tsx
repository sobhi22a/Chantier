import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { SiteTypesBrowserContainer } from "../containers/SiteTypesBrowser.container";

/** Page « Types d'ouvrage » (route `/site-types`). */
const SiteTypesSection = () => {
  const { t } = useTranslation("sites");

  return (
    <Stack gap="md">
      <title>{t("siteTypesAdmin.title")}</title>
      <Title order={1}>{t("siteTypesAdmin.title")}</Title>
      <SiteTypesBrowserContainer />
    </Stack>
  );
};

export default SiteTypesSection;
