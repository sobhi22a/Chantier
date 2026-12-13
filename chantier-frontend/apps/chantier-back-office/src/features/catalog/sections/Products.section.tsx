import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { ProductsBrowserContainer } from "../containers/ProductsBrowser.container";

/** Page « Produits du catalogue » (route `/catalog/products`). */
const ProductsSection = () => {
  const { t } = useTranslation("catalog");

  return (
    <PageShell title={t("products.title")}>
      <ProductsBrowserContainer />
    </PageShell>
  );
};

export default ProductsSection;
