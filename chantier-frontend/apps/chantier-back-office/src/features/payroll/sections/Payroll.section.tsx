import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { PayrollContainer } from "../containers/Payroll.container";

/** Paie des ouvriers (route `/team/payroll`). */
const PayrollSection = () => {
  const { t } = useTranslation("team");

  return (
    <PageShell title={t("payroll.title")}>
      <PayrollContainer />
    </PageShell>
  );
};

export default PayrollSection;
