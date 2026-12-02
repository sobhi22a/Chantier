import { Button, Drawer, Group, Stack } from "@mantine/core";
import { IconArrowBackUp, IconArrowsExchange, IconBan, IconCircleCheck, IconMessageQuestion, IconPencil, IconSend, IconX } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useCashBoxesGetQuery,
  useCashBoxesMineQuery,
  useCashControlApproveMutation,
  useCashControlRejectMutation,
  useCashControlRequestInfoMutation,
  useCashControlUndoReviewMutation,
  useCashExpensesCancelMutation,
  useCashExpensesGetQuery,
  useCashExpensesMoveMutation,
  useCashExpensesResubmitMutation,
  useCashPhotosDeleteMutation,
  useCashSettingsGetQuery,
  type CashExpensePhotoItem,
} from "@chantier-frontend/api-core";
import { GenericConfirmDialogComponent, GenericErrorComponent, GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { CashPhotos } from "../components/CashPhotos.component";
import { ExpenseDetailView } from "../components/ExpenseDetailView.component";
import { MoveExpenseDialog } from "../components/MoveExpenseDialog.component";
import { NoteDialog } from "../components/NoteDialog.component";
import { ReasonDialog } from "../components/ReasonDialog.component";
import { ReplyDialog } from "../components/ReplyDialog.component";
import { canAddPhoto, DEFAULT_MAX_PHOTO_BYTES, DEFAULT_MAX_PHOTOS, isExpenseEditable, OTHER_REASON } from "../types/cashTypes";
import { ExpenseFormModalContainer } from "./ExpenseFormModal.container";
import { useCashPhotoUpload } from "./useCashPhotoUpload";
import { useCashRights } from "./useCashRights";

export interface ExpenseDrawerContainerProps {
  boxId: string;
  expenseId: string;
  onClose: () => void;
}

/**
 * Tiroir d'une dépense : détail, photos, historique, et les actions que le rôle et l'état permettent (corriger, annuler, ajouter ou
 * retirer une photo). Une action interdite est absente, pas grisée ; le serveur refuse de toute façon (`TRANSITION_INTERDITE`,
 * `CAISSE_CLOTUREE`). Seul le titulaire agit : la direction consulte et ne modifie jamais une dépense (CA-CAI-006.9).
 */
export const ExpenseDrawerContainer = ({ boxId, expenseId, onClose }: ExpenseDrawerContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const rights = useCashRights();
  const [editing, setEditing] = useState(false);
  const [cancelling, setCancelling] = useState(false);
  const [step, setStep] = useState<"reject" | "info" | "undo" | "reply" | "move" | null>(null);
  const [removing, setRemoving] = useState<{ photo: CashExpensePhotoItem; index: number } | null>(null);
  const [cancelExpense] = useCashExpensesCancelMutation();
  const [deletePhoto, deleteState] = useCashPhotosDeleteMutation();
  const [approve, approveState] = useCashControlApproveMutation();
  const [reject] = useCashControlRejectMutation();
  const [requestInfo] = useCashControlRequestInfoMutation();
  const [undoReview] = useCashControlUndoReviewMutation();
  const [resubmit] = useCashExpensesResubmitMutation();
  const [moveExpense] = useCashExpensesMoveMutation();
  const mine = useCashBoxesMineQuery({}, { skip: step !== "move" });

  const expenseQuery = useCashExpensesGetQuery({ boxId, expenseId });
  const boxQuery = useCashBoxesGetQuery({ boxId });
  const settings = useCashSettingsGetQuery();
  const photoUpload = useCashPhotoUpload({ maxPhotoBytes: settings.data?.maxPhotoBytes ?? DEFAULT_MAX_PHOTO_BYTES });

  const expense = expenseQuery.data;
  const box = boxQuery.data?.cashBox;
  const holder = box !== undefined && rights.isHolder(box);
  const open = box?.status === "Open";
  const editable = holder && open && expense !== undefined && isExpenseEditable(expense.status);
  const canAdd = holder && open && expense !== undefined && canAddPhoto(expense.status);
  // La direction contrôle les dépenses des autres, jamais les siennes : le serveur refuse (`AUTO_CONTROLE_INTERDIT`) et l'écran ne les propose pas.
  const controllable = rights.canControl && box !== undefined && !holder && open && expense !== undefined;
  const status = expense?.status;
  const max = settings.data?.maxPhotosPerExpense ?? DEFAULT_MAX_PHOTOS;
  const used = expense ? Math.max(expense.photoCount + expense.pendingPhotoCount, expense.photos.length) : 0;

  const removePhoto = async () => {
    if (!removing) return;
    try {
      await deletePhoto({ boxId, expenseId, photoId: removing.photo.id }).unwrap();
      showNotification({ type: "success", message: t("cash:photos.removed", { index: removing.index }) });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setRemoving(null);
    }
  };

  /** Une action de contrôle ou de renvoi : notification de réussite ; en cas d'échec (version périmée...), la dépense est relue. */
  const run = async (action: () => Promise<unknown>, doneKey: string): Promise<unknown> => {
    try {
      await action();
      if (expense) showNotification({ type: "success", message: t(doneKey, { number: expense.number }) });
      setStep(null);
      return undefined;
    } catch (caught) {
      void expenseQuery.refetch();
      return caught;
    }
  };

  const approveExpense = async () => {
    if (!expense) return;
    const failure = await run(() => approve({ boxId, expenseId, approveCashExpenseBody: { version: expense.version } }).unwrap(), "cash:control.approved");
    if (failure) showNotification({ type: "error", message: getMessage(failure) });
  };

  return (
    <Drawer
      opened
      onClose={onClose}
      position="right"
      size="lg"
      title={expense ? t("cash:detail.title", { number: expense.number }) : t("cash:detail.loading")}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      {expenseQuery.isLoading ? <GenericLoaderComponent /> : null}
      {expenseQuery.isError ? <GenericErrorComponent {...describe(expenseQuery.error)} onRetry={() => void expenseQuery.refetch()} /> : null}

      {expense ? (
        <Stack gap="md">
          {controllable ? (
            <Group gap="xs" role="group" aria-label={t("cash:control.actions")}>
              {status === "Submitted" || status === "NeedsInfo" ? (
                <>
                  <Button color="green" leftSection={<IconCircleCheck size={16} aria-hidden />} loading={approveState.isLoading} onClick={() => void approveExpense()}>
                    {t("cash:control.approve")}
                  </Button>
                  {status === "Submitted" ? (
                    <Button variant="default" leftSection={<IconMessageQuestion size={16} aria-hidden />} onClick={() => setStep("info")}>
                      {t("cash:control.requestInfo")}
                    </Button>
                  ) : null}
                  <Button color="red" variant="light" leftSection={<IconX size={16} aria-hidden />} onClick={() => setStep("reject")}>
                    {t("cash:control.reject")}
                  </Button>
                </>
              ) : null}
              {status === "Approved" || status === "Rejected" ? (
                <Button variant="default" leftSection={<IconArrowBackUp size={16} aria-hidden />} onClick={() => setStep("undo")}>
                  {t("cash:control.undo")}
                </Button>
              ) : null}
            </Group>
          ) : null}
          {holder && open && status === "NeedsInfo" ? (
            <Button leftSection={<IconSend size={16} aria-hidden />} onClick={() => setStep("reply")}>
              {t("cash:reply.action")}
            </Button>
          ) : null}
          {editable ? (
            <Group gap="xs" role="group" aria-label={t("cash:detail.actions")}>
              <Button variant="default" leftSection={<IconPencil size={16} aria-hidden />} onClick={() => setEditing(true)}>
                {t("cash:detail.edit")}
              </Button>
              <Button variant="default" leftSection={<IconArrowsExchange size={16} aria-hidden />} onClick={() => setStep("move")}>
                {t("cash:move.action")}
              </Button>
              <Button color="red" variant="light" leftSection={<IconBan size={16} aria-hidden />} onClick={() => setCancelling(true)}>
                {t("cash:detail.cancel")}
              </Button>
            </Group>
          ) : null}

          <ExpenseDetailView
            expense={expense}
            photos={
              <CashPhotos
                photos={expense.photos}
                used={used}
                max={max}
                canAdd={canAdd}
                canRemove={editable}
                uploading={photoUpload.uploading}
                error={photoUpload.error}
                onAdd={(file) => void photoUpload.add(file, { boxId, expenseId, number: expense.number })}
                canRetry={photoUpload.canRetry}
                onRetry={() => void photoUpload.retry()}
                onRemove={(photo) => setRemoving({ photo, index: expense.photos.findIndex((candidate) => candidate.id === photo.id) + 1 })}
              />
            }
          />

          {step === "reject" ? (
            <ReasonDialog
              title={t("cash:control.rejectTitle", { number: expense.number })}
              intro={t("cash:control.rejectIntro")}
              confirmLabel={t("cash:control.reject")}
              list="expenseRejection"
              reasons={settings.data?.reasons.expenseRejection ?? [OTHER_REASON]}
              onSubmit={(values) =>
                run(
                  () =>
                    reject({
                      boxId,
                      expenseId,
                      reviewCashExpenseBody: {
                        version: expense.version,
                        reasonCode: values.reasonCode,
                        reasonNote: values.reasonNote.trim() === "" ? null : values.reasonNote.trim(),
                      },
                    }).unwrap(),
                  "cash:control.rejected",
                )
              }
              onCancel={() => setStep(null)}
            />
          ) : null}
          {step === "info" ? (
            <NoteDialog
              title={t("cash:control.infoTitle", { number: expense.number })}
              intro={t("cash:control.infoIntro")}
              noteLabel={t("cash:control.infoNote")}
              confirmLabel={t("cash:control.requestInfo")}
              onSubmit={(values) =>
                run(() => requestInfo({ boxId, expenseId, reviewCashExpenseBody: { version: expense.version, reasonNote: values.reasonNote } }).unwrap(), "cash:control.infoDone")
              }
              onCancel={() => setStep(null)}
            />
          ) : null}
          {step === "undo" ? (
            <NoteDialog
              title={t("cash:control.undoTitle", { number: expense.number })}
              intro={t("cash:control.undoIntro")}
              noteLabel={t("cash:control.undoNote")}
              confirmLabel={t("cash:control.undo")}
              onSubmit={(values) =>
                run(() => undoReview({ boxId, expenseId, reviewCashExpenseBody: { version: expense.version, reasonNote: values.reasonNote } }).unwrap(), "cash:control.undone")
              }
              onCancel={() => setStep(null)}
            />
          ) : null}
          {step === "reply" ? (
            <ReplyDialog
              title={t("cash:reply.title", { number: expense.number })}
              request={expense.review?.note ?? null}
              onSubmit={(reply) => run(() => resubmit({ boxId, expenseId, resubmitCashExpenseBody: { reply } }).unwrap(), "cash:reply.done")}
              onCancel={() => setStep(null)}
            />
          ) : null}
          {step === "move" ? (
            <MoveExpenseDialog
              number={expense.number}
              targets={(mine.data?.items ?? [])
                .filter((candidate) => candidate.id !== boxId && candidate.status === "Open")
                .map((candidate) => ({ id: candidate.id, label: `${candidate.siteCode} · ${candidate.number}` }))}
              onSubmit={(targetId) =>
                run(() => moveExpense({ boxId, expenseId, moveCashExpenseRequest: { targetCashBoxId: targetId, newClientId: crypto.randomUUID() } }).unwrap(), "cash:move.done")
              }
              onCancel={() => setStep(null)}
            />
          ) : null}
          {editing && box ? <ExpenseFormModalContainer box={box} expense={expense} onClose={() => setEditing(false)} /> : null}
          {cancelling ? (
            <ReasonDialog
              title={t("cash:cancelExpense.title", { number: expense.number })}
              intro={t("cash:cancelExpense.intro")}
              confirmLabel={t("cash:cancelExpense.confirm")}
              list="expenseCancellation"
              reasons={settings.data?.reasons.expenseCancellation ?? [OTHER_REASON]}
              onSubmit={async (values) => {
                try {
                  await cancelExpense({
                    boxId,
                    expenseId,
                    cancelCashExpenseBody: { reasonCode: values.reasonCode, reasonNote: values.reasonNote.trim() === "" ? null : values.reasonNote.trim() },
                  }).unwrap();
                  showNotification({ type: "success", message: t("cash:cancelExpense.done", { number: expense.number }) });
                  setCancelling(false);
                  return undefined;
                } catch (error) {
                  return error;
                }
              }}
              onCancel={() => setCancelling(false)}
            />
          ) : null}
          <GenericConfirmDialogComponent
            opened={removing !== null}
            danger
            title={t("cash:photos.removeTitle")}
            message={t("cash:photos.removeMessage", { index: removing?.index ?? 0 })}
            confirmLabel={t("cash:photos.removeConfirm")}
            loading={deleteState.isLoading}
            onCancel={() => setRemoving(null)}
            onConfirm={() => void removePhoto()}
          />
        </Stack>
      ) : null}
    </Drawer>
  );
};
