import { Modal } from "@mantine/core";
import { useRef } from "react";
import { useTranslation } from "react-i18next";

import { useCashFundingsCreateMutation, type CashBoxResponse } from "@chantier-frontend/api-core";
import { formatAmount } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FundingForm } from "../components/FundingForm.component";
import { toCreateFundingRequest, type FundingFormValues } from "../types/cashForms.zod";

export interface FundingModalContainerProps {
  box: CashBoxResponse;
  onClose: () => void;
}

/**
 * Alimenter une caisse : `clientId` posé à l'ouverture (un double appui ne crée qu'une remise, CA-CAI-002.7). Le solde ne change
 * pas : « en attente de confirmation » jusqu'au « J'ai reçu » du chef. Une remise marquée « Doublon possible » est signalée.
 */
export const FundingModalContainer = ({ box, onClose }: FundingModalContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { showNotification } = useNotifications();
  const [createFunding] = useCashFundingsCreateMutation();
  const clientId = useRef(crypto.randomUUID());

  const submit = async (values: FundingFormValues): Promise<unknown> => {
    try {
      const { transfer } = await createFunding({ boxId: box.id, createCashFundingRequest: toCreateFundingRequest(values, clientId.current) }).unwrap();
      showNotification({
        type: "success",
        message: t("cash:funding.done", { number: transfer.number, amount: formatAmount(transfer.amount), name: box.holderName }),
      });
      if (transfer.marks.includes("PossibleDuplicate")) {
        showNotification({ type: "warning", message: t("cash:funding.duplicateMark", { number: transfer.number }) });
      }
      onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  return (
    <Modal opened onClose={onClose} size="lg" title={t("cash:funding.title", { box: `${box.siteCode} / ${box.number}` })} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      <FundingForm boxId={box.id} target={`${box.holderName} · ${box.siteCode}`} onSubmit={submit} onCancel={onClose} />
    </Modal>
  );
};
