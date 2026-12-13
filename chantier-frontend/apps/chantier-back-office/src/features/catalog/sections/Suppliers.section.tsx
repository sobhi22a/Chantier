import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { SuppliersBrowserContainer } from "../containers/SuppliersBrowser.container";

/** Page « Fournisseurs » (route `/catalog/suppliers`). */
const SuppliersSection = () => {
  const { t } = useTranslation("catalog");

  return (
    <PageShell title={t("suppliers.title")}>
      <SuppliersBrowserContainer />
    </PageShell>
  );
};

export default SuppliersSection;
