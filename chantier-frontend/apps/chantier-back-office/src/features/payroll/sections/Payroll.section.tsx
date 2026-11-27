import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { PayrollContainer } from "../containers/Payroll.container";

/** Paie des ouvriers (route `/team/payroll`). */
const PayrollSection = () => {
  const { t } = useTranslation("team");

  return (
    <Stack gap="md">
      <title>{t("payroll.title")}</title>
      <Title order={1}>{t("payroll.title")}</Title>
      <PayrollContainer />
    </Stack>
  );
};

export default PayrollSection;
