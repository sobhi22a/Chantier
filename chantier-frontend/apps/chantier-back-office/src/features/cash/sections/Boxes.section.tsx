import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { HoldersContainer } from "../containers/Holders.container";

/** Caisses de tous les chefs (route `/cash/boxes`) : une ligne par chef, dépliable par caisse. */
const BoxesSection = () => {
  const { t } = useTranslation("cash");

  return (
    <Stack gap="md">
      <title>{t("holders.title")}</title>
      <Title order={1}>{t("holders.title")}</Title>
      <HoldersContainer />
    </Stack>
  );
};

export default BoxesSection;
