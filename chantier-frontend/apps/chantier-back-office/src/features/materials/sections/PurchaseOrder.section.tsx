import { useParams } from "react-router-dom";

import { PurchaseOrderContainer } from "../containers/PurchaseOrder.container";

/** Bon de commande (route `/materials/purchase-orders/:siteId/:purchaseOrderId`). */
const PurchaseOrderSection = () => {
  const { siteId = "", purchaseOrderId = "" } = useParams<{ siteId: string; purchaseOrderId: string }>();

  return <PurchaseOrderContainer siteId={siteId} purchaseOrderId={purchaseOrderId} />;
};

export default PurchaseOrderSection;
