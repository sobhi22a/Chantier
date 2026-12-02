import { Modal } from "@mantine/core";
import { useRef } from "react";
import { useTranslation } from "react-i18next";

import { useCashReturnsCreateMutation, useCashReturnsCreateObservedMutation, type CashBoxResponse } from "@chantier-frontend/api-core";
import { formatAmount } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { ReturnForm } from "../components/ReturnForm.component";
import { toCreateReturnRequest, toObservedReturnRequest, type FundingFormValues } from "../types/cashForms.zod";

export interface ReturnModalContainerProps {
  box: CashBoxResponse;
  /** Direction : constate une restitution (créée confirmée) ; sinon le titulaire rend de l'argent (à confirmer par la direction). */
  observed?: boolean;
  onClose: () => void;
}

/**
 * Rendre de l'argent (titulaire) ou constater une restitution (direction). `clientId` posé à l'ouverture : un double appui ne crée
 * qu'une restitution (CA-CAI-010.1).
 */
export const ReturnModalContainer = ({ box, observed = false, onClose }: ReturnModalContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { showNotification } = useNotifications();
  const [createReturn] = useCashReturnsCreateMutation();
  const [createObserved] = useCashReturnsCreateObservedMutation();
  const clientId = useRef(crypto.randomUUID());

  const submit = async (values: FundingFormValues): Promise<unknown> => {
    try {
      const { transfer } = observed
        ? await createObserved({ boxId: box.id, observedCashReturnRequest: toObservedReturnRequest(values, clientId.current) }).unwrap()
        : await createReturn({ boxId: box.id, createCashReturnRequest: toCreateReturnRequest(values, clientId.current) }).unwrap();
      showNotification({
        type: "success",
        message: t(observed ? "cash:return.doneObserved" : "cash:return.done", { number: transfer.number, amount: formatAmount(transfer.amount) }),
      });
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
      size="lg"
      title={t(observed ? "cash:return.titleObserved" : "cash:return.title", { box: `${box.siteCode} / ${box.number}` })}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      <ReturnForm target={`${box.holderName} · ${box.siteCode}`} available={box.available} observed={observed} onSubmit={submit} onCancel={onClose} />
    </Modal>
  );
};
