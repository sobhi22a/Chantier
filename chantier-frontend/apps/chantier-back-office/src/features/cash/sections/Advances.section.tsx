import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { AdvancesContainer } from "../containers/Advances.container";

/** Avances aux personnes (route `/cash/advances`) : par personne et par chantier, sur un mois, pour la retenue à saisir sur la paie. */
const AdvancesSection = () => {
  const { t } = useTranslation("cash");

  return (
    <Stack gap="md">
      <title>{t("advances.title")}</title>
      <Title order={1}>{t("advances.title")}</Title>
      <AdvancesContainer />
    </Stack>
  );
};

export default AdvancesSection;
