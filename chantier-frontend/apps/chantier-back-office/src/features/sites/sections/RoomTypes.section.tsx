import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { RoomTypesBrowserContainer } from "../containers/RoomTypesBrowser.container";

/** Page « Types de local » (route `/room-types`). */
const RoomTypesSection = () => {
  const { t } = useTranslation("sites");

  return (
    <Stack gap="md">
      <title>{t("roomTypesAdmin.title")}</title>
      <Title order={1}>{t("roomTypesAdmin.title")}</Title>
      <RoomTypesBrowserContainer />
    </Stack>
  );
};

export default RoomTypesSection;
