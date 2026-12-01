import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { RequestStatusesBrowserContainer } from "../containers/RequestStatusesBrowser.container";

/** Page « Statuts des demandes » (route `/catalog/request-statuses`), administration. */
const RequestStatusesSection = () => {
  const { t } = useTranslation("materials");

  return (
    <Stack gap="md">
      <title>{t("statusAdmin.title")}</title>
      <Title order={1}>{t("statusAdmin.title")}</Title>
      <RequestStatusesBrowserContainer />
    </Stack>
  );
};

export default RequestStatusesSection;
