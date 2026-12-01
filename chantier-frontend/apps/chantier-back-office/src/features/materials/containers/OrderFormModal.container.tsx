import { Modal } from "@mantine/core";
import { useMediaQuery } from "@mantine/hooks";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useOrdersUpdateMutation } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { useNotifications } from "@chantier-frontend/user-interface";

import { OrderForm } from "../components/OrderForm.component";
import { orderToFormValues, toUpdateOrderRequest, type OrderFormValues } from "../types/orderForm.zod";
import { asRequestDetail, type RequestDetail } from "../types/requestTypes";

export interface OrderFormModalContainerProps {
  /** Demande commandée dont on modifie la commande. */
  request: RequestDetail;
  onClose: () => void;
}

/**
 * Modification de la commande d'une demande (CA-MAT-005), avec la version lue. La création passe par la fenêtre de commande
 * (`GroupOrderModalContainer`), pour une demande comme pour plusieurs.
 */
export const OrderFormModalContainer = ({ request, onClose }: OrderFormModalContainerProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const { can } = usePermissions();
  const { showNotification } = useNotifications();
  const fullScreen = useMediaQuery("(max-width: 48em)");
  const [updateOrder] = useOrdersUpdateMutation();
  const [edited, setEdited] = useState<RequestDetail>(request);
  // Prix et référence externe : seulement avec `Prices.View` (le serveur les omet sinon).
  const withCommercial = can("Prices.View");

  const handleSubmit = async (values: OrderFormValues): Promise<unknown> => {
    try {
      const saved = asRequestDetail(
        await updateOrder({
          siteId: edited.siteId,
          requestId: edited.id,
          updateOrderRequest: toUpdateOrderRequest(values, edited, withCommercial),
        }).unwrap(),
      );
      showNotification({ type: "success", message: t("materials:order.updated", { number: saved.number }) });
      if (saved.order && saved.order.plannedAfterNeedDays > 0) {
        showNotification({ type: "warning", message: t("materials:order.plannedAfterNeed", { count: saved.order.plannedAfterNeedDays }) });
      }
      onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  return (
    <Modal
      opened
      onClose={onClose}
      size="min(1100px, 100%)"
      fullScreen={fullScreen}
      title={t("materials:order.editTitle", { number: request.number })}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      <OrderForm
        key={edited.order?.version ?? "new"}
        request={edited}
        initialValues={orderToFormValues(edited)}
        withCommercial={withCommercial}
        onSubmit={handleSubmit}
        onCancel={onClose}
        onConflictReload={setEdited}
      />
    </Modal>
  );
};
