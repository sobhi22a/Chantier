import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { ToControlContainer } from "../containers/ToControl.container";

/** Dépenses à contrôler (route `/cash/to-control`) : de tous les chefs, les plus anciennes d'abord, approbation par lot. */
const ToControlSection = () => {
  const { t } = useTranslation("cash");

  return (
    <Stack gap="md">
      <title>{t("toControl.title")}</title>
      <Title order={1}>{t("toControl.title")}</Title>
      <ToControlContainer />
    </Stack>
  );
};

export default ToControlSection;
