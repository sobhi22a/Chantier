import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { HoldersContainer } from "../containers/Holders.container";

/** Caisses de tous les chefs (route `/cash/boxes`) : une ligne par chef, dépliable par caisse. */
const BoxesSection = () => {
  const { t } = useTranslation("cash");

  return (
    <PageShell title={t("holders.title")}>
      <HoldersContainer />
    </PageShell>
  );
};

export default BoxesSection;
