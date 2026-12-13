import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { ToControlContainer } from "../containers/ToControl.container";

/** Dépenses à contrôler (route `/cash/to-control`) : de tous les chefs, les plus anciennes d'abord, approbation par lot. */
const ToControlSection = () => {
  const { t } = useTranslation("cash");

  return (
    <PageShell title={t("toControl.title")}>
      <ToControlContainer />
    </PageShell>
  );
};

export default ToControlSection;
