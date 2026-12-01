import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { RolesBrowserContainer } from "../containers/RolesBrowser.container";

/** Page « Rôles et droits » (route `/admin/roles`). */
const RolesSection = () => {
  const { t } = useTranslation("team");

  return (
    <Stack gap="md">
      <title>{t("roles.title")}</title>
      <Title order={1}>{t("roles.title")}</Title>
      <RolesBrowserContainer />
    </Stack>
  );
};

export default RolesSection;
