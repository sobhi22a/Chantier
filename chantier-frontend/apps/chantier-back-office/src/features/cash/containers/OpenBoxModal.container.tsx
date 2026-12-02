import { Modal } from "@mantine/core";
import { useRef } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useCashBoxesEligibleHoldersQuery, useCashBoxesOpenMutation, type CashBoxDetailResponse } from "@chantier-frontend/api-core";
import { GenericErrorComponent, GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { OpenBoxForm } from "../components/OpenBoxForm.component";
import { toOpenBoxRequest, type OpenBoxFormValues } from "../types/cashForms.zod";

export interface OpenBoxModalContainerProps {
  onClose: () => void;
  onOpened?: (opened: CashBoxDetailResponse) => void;
}

/**
 * Ouverture d'une caisse par la direction : le `clientId` est posé à l'ouverture de la fenêtre, donc un double appui (ou deux
 * directeurs au même instant) ne crée qu'une caisse et une alimentation (CA-CAI-001.4). La caisse et son premier montant (à
 * confirmer par le chef) naissent dans la même transaction du serveur.
 */
export const OpenBoxModalContainer = ({ onClose, onOpened }: OpenBoxModalContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const holders = useCashBoxesEligibleHoldersQuery();
  const [openBox] = useCashBoxesOpenMutation();
  const clientId = useRef(crypto.randomUUID());

  const submit = async (values: OpenBoxFormValues): Promise<unknown> => {
    try {
      const opened = await openBox({ openCashBoxRequest: toOpenBoxRequest(values, clientId.current) }).unwrap();
      showNotification({
        type: "success",
        message: t("cash:open.done", { box: `${opened.cashBox.siteCode} / ${opened.cashBox.number}`, name: opened.cashBox.holderName }),
      });
      if (onOpened) onOpened(opened);
      else onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  return (
    <Modal opened onClose={onClose} size="lg" title={t("cash:open.title")} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      {holders.isLoading ? <GenericLoaderComponent /> : null}
      {holders.isError ? <GenericErrorComponent {...describe(holders.error)} onRetry={() => void holders.refetch()} /> : null}
      {holders.data ? <OpenBoxForm holders={holders.data.items} onSubmit={submit} onCancel={onClose} /> : null}
    </Modal>
  );
};
