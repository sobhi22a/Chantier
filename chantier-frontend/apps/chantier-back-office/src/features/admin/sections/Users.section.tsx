import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { UsersBrowserContainer } from "../containers/UsersBrowser.container";

/** Page « Utilisateurs » (route `/admin/users`). */
const UsersSection = () => {
  const { t } = useTranslation("team");

  return (
    <Stack gap="md">
      <title>{t("users.title")}</title>
      <Title order={1}>{t("users.title")}</Title>
      <UsersBrowserContainer />
    </Stack>
  );
};

export default UsersSection;
