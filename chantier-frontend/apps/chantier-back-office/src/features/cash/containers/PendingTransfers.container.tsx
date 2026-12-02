import { Button, Stack, Title } from "@mantine/core";
import { IconBan, IconCircleCheck, IconMessageOff } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useCashFundingsCancelMutation,
  useCashFundingsConfirmMutation,
  useCashFundingsDisputeMutation,
  useCashReturnsCancelMutation,
  useCashReturnsConfirmMutation,
  useCashReturnsDisputeMutation,
  useCashSettingsGetQuery,
  type CashBoxResponse,
  type CashTransferResponse,
} from "@chantier-frontend/api-core";
import { formatAmount } from "@chantier-frontend/i18n";
import { GenericConfirmDialogComponent, useNotifications } from "@chantier-frontend/user-interface";

import { NoteDialog } from "../components/NoteDialog.component";
import { ReasonDialog } from "../components/ReasonDialog.component";
import { ReceiptDialog } from "../components/ReceiptDialog.component";
import { TransferCard } from "../components/TransferCard.component";
import { toDisputeBody } from "../types/cashForms.zod";
import { isFundingCancellable } from "../types/cashTypes";
import { useCashRights } from "./useCashRights";

type Dialog = {
  kind: "receipt" | "dispute" | "cancel" | "returnConfirm" | "returnDispute" | "returnCancel";
  transfer: CashTransferResponse;
};

export interface PendingTransfersContainerProps {
  box: CashBoxResponse;
  /** Remises À confirmer et Contestées de la fiche (alimentations et restitutions) : celles que la direction ou le chef doit encore traiter. */
  transfers: readonly CashTransferResponse[];
}

/**
 * Remises à traiter. Alimentation : le titulaire confirme (« J'ai reçu », deux gestes) ou conteste avec un motif ; la direction annule
 * (remarque) une alimentation non confirmée et ressaisit. Restitution : la direction confirme ou conteste (jamais sa propre saisie, le
 * serveur refuse) ; le titulaire annule la sienne tant qu'elle n'est pas confirmée ; la direction n'annule qu'une restitution contestée.
 * Une action interdite n'est pas affichée : le serveur refuse de toute façon.
 */
export const PendingTransfersContainer = ({ box, transfers }: PendingTransfersContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const rights = useCashRights();
  const settings = useCashSettingsGetQuery();
  const [dialog, setDialog] = useState<Dialog | null>(null);
  const [confirm, confirmState] = useCashFundingsConfirmMutation();
  const [dispute] = useCashFundingsDisputeMutation();
  const [cancel] = useCashFundingsCancelMutation();
  const [confirmReturn, confirmReturnState] = useCashReturnsConfirmMutation();
  const [disputeReturn] = useCashReturnsDisputeMutation();
  const [cancelReturn] = useCashReturnsCancelMutation();
  const close = () => setDialog(null);

  if (transfers.length === 0) return null;

  const holder = rights.isHolder(box);
  const manager = rights.canManage;

  const confirmReceipt = async (transfer: CashTransferResponse) => {
    try {
      await confirm({ boxId: box.id, fundingId: transfer.id }).unwrap();
      showNotification({ type: "success", message: t("cash:receipt.done", { number: transfer.number, amount: formatAmount(transfer.amount) }) });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      close();
    }
  };

  const confirmReturnReceipt = async (transfer: CashTransferResponse) => {
    try {
      await confirmReturn({ boxId: box.id, returnId: transfer.id }).unwrap();
      showNotification({ type: "success", message: t("cash:returnTransfer.confirmDone", { number: transfer.number, amount: formatAmount(transfer.amount) }) });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      close();
    }
  };

  /** Contester ou annuler une restitution : une remarque obligatoire, `undefined` si l'action a réussi (le dialogue se ferme). */
  const submitReturnNote = (action: "dispute" | "cancel", transfer: CashTransferResponse) => async (values: { reasonNote: string }) => {
    try {
      const args = { boxId: box.id, returnId: transfer.id, cashReturnReasonBody: { reasonNote: values.reasonNote } };
      await (action === "dispute" ? disputeReturn(args) : cancelReturn(args)).unwrap();
      showNotification({ type: "success", message: t(`cash:returnTransfer.${action}Done`, { number: transfer.number }) });
      close();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  return (
    <Stack gap="xs" component="section" aria-label={t("cash:transfer.pendingTitle")}>
      <Title order={3} size="h4">
        {t("cash:transfer.pendingTitle")}
      </Title>
      <Stack component="ul" gap="sm" m={0} p={0} style={{ listStyle: "none" }}>
        {transfers.map((transfer) => {
          const isReturn = transfer.kind === "Return";
          const waiting = transfer.status === "AwaitingConfirmation";
          return (
            <TransferCard
              key={transfer.id}
              transfer={transfer}
              actions={
                <>
                  {!isReturn && holder && waiting ? (
                    <>
                      <Button color="green" leftSection={<IconCircleCheck size={18} aria-hidden />} onClick={() => setDialog({ kind: "receipt", transfer })}>
                        {t("cash:transfer.received")}
                      </Button>
                      <Button color="red" variant="light" leftSection={<IconMessageOff size={18} aria-hidden />} onClick={() => setDialog({ kind: "dispute", transfer })}>
                        {t("cash:transfer.dispute")}
                      </Button>
                    </>
                  ) : null}
                  {!isReturn && manager && isFundingCancellable(transfer.status) ? (
                    <Button color="red" variant="light" leftSection={<IconBan size={18} aria-hidden />} onClick={() => setDialog({ kind: "cancel", transfer })}>
                      {t("cash:transfer.cancel")}
                    </Button>
                  ) : null}
                  {isReturn && manager && !holder && waiting ? (
                    <>
                      <Button color="green" leftSection={<IconCircleCheck size={18} aria-hidden />} onClick={() => setDialog({ kind: "returnConfirm", transfer })}>
                        {t("cash:returnTransfer.confirm")}
                      </Button>
                      <Button color="red" variant="light" leftSection={<IconMessageOff size={18} aria-hidden />} onClick={() => setDialog({ kind: "returnDispute", transfer })}>
                        {t("cash:returnTransfer.dispute")}
                      </Button>
                    </>
                  ) : null}
                  {isReturn && ((holder && isFundingCancellable(transfer.status)) || (manager && transfer.status === "Disputed")) ? (
                    <Button color="red" variant="light" leftSection={<IconBan size={18} aria-hidden />} onClick={() => setDialog({ kind: "returnCancel", transfer })}>
                      {t("cash:returnTransfer.cancel")}
                    </Button>
                  ) : null}
                </>
              }
            />
          );
        })}
      </Stack>

      {dialog?.kind === "receipt" ? (
        <ReceiptDialog transfer={dialog.transfer} box={box} loading={confirmState.isLoading} onConfirm={() => void confirmReceipt(dialog.transfer)} onCancel={close} />
      ) : null}
      {dialog?.kind === "dispute" ? (
        <ReasonDialog
          title={t("cash:dispute.title", { number: dialog.transfer.number })}
          intro={t("cash:dispute.intro", { amount: formatAmount(dialog.transfer.amount) })}
          confirmLabel={t("cash:dispute.confirm")}
          list="fundingDispute"
          reasons={settings.data?.reasons.fundingDispute ?? []}
          withReceivedAmount
          onSubmit={async (values) => {
            try {
              await dispute({ boxId: box.id, fundingId: dialog.transfer.id, disputeCashFundingBody: toDisputeBody(values) }).unwrap();
              showNotification({ type: "success", message: t("cash:dispute.done", { number: dialog.transfer.number }) });
              close();
              return undefined;
            } catch (error) {
              return error;
            }
          }}
          onCancel={close}
        />
      ) : null}
      {dialog?.kind === "cancel" ? (
        <NoteDialog
          title={t("cash:cancelFunding.title", { number: dialog.transfer.number })}
          intro={t("cash:cancelFunding.intro", { amount: formatAmount(dialog.transfer.amount) })}
          noteLabel={t("cash:cancelFunding.note")}
          confirmLabel={t("cash:cancelFunding.confirm")}
          onSubmit={async (values) => {
            try {
              await cancel({ boxId: box.id, fundingId: dialog.transfer.id, cancelCashFundingBody: { reasonNote: values.reasonNote } }).unwrap();
              showNotification({ type: "success", message: t("cash:cancelFunding.done", { number: dialog.transfer.number }) });
              close();
              return undefined;
            } catch (error) {
              return error;
            }
          }}
          onCancel={close}
        />
      ) : null}
      <GenericConfirmDialogComponent
        opened={dialog?.kind === "returnConfirm"}
        title={t("cash:returnTransfer.confirmTitle", { number: dialog?.transfer.number ?? "" })}
        message={t("cash:returnTransfer.confirmMessage", { amount: formatAmount(dialog?.transfer.amount ?? 0), name: box.holderName })}
        confirmLabel={t("cash:returnTransfer.confirm")}
        loading={confirmReturnState.isLoading}
        onCancel={close}
        onConfirm={() => (dialog ? void confirmReturnReceipt(dialog.transfer) : undefined)}
      />
      {dialog?.kind === "returnDispute" ? (
        <NoteDialog
          title={t("cash:returnTransfer.disputeTitle", { number: dialog.transfer.number })}
          intro={t("cash:returnTransfer.disputeIntro", { amount: formatAmount(dialog.transfer.amount) })}
          noteLabel={t("cash:returnTransfer.disputeNote")}
          confirmLabel={t("cash:returnTransfer.dispute")}
          onSubmit={submitReturnNote("dispute", dialog.transfer)}
          onCancel={close}
        />
      ) : null}
      {dialog?.kind === "returnCancel" ? (
        <NoteDialog
          title={t("cash:returnTransfer.cancelTitle", { number: dialog.transfer.number })}
          intro={t("cash:returnTransfer.cancelIntro", { amount: formatAmount(dialog.transfer.amount) })}
          noteLabel={t("cash:returnTransfer.cancelNote")}
          confirmLabel={t("cash:returnTransfer.cancel")}
          onSubmit={submitReturnNote("cancel", dialog.transfer)}
          onCancel={close}
        />
      ) : null}
    </Stack>
  );
};
