import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { AdvancesContainer } from "../containers/Advances.container";

/** Avances aux personnes (route `/cash/advances`) : par personne et par chantier, sur un mois, pour la retenue à saisir sur la paie. */
const AdvancesSection = () => {
  const { t } = useTranslation("cash");

  return (
    <PageShell title={t("advances.title")}>
      <AdvancesContainer />
    </PageShell>
  );
};

export default AdvancesSection;
