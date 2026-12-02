import { Alert, Button, Group, Modal, Stack, Text } from "@mantine/core";
import { IconCashPlus, IconCashOff, IconEye, IconInfoCircle, IconLock, IconPlus, IconPrinter, IconReportMoney, IconTargetArrow } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useLocation } from "react-router-dom";

import {
  useApiErrorMessage,
  useCashBoxesCloseMutation,
  useCashBoxesGetQuery,
  useCashBoxesLedgerQuery,
  useCashBoxesSetThresholdMutation,
  type CashBoxResponse,
} from "@chantier-frontend/api-core";
import { GenericErrorComponent, GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { cashExpensePath } from "../../../app/providers/router/navigationRoutes";
import { BoxPrint } from "../components/BoxPrint.component";
import { BoxSummary } from "../components/BoxSummary.component";
import { CloseBoxDialog } from "../components/CloseBoxDialog.component";
import { ExpenseShortList } from "../components/ExpenseShortList.component";
import { ThresholdForm } from "../components/ThresholdForm.component";
import { parseThreshold, type ThresholdFormValues } from "../types/cashForms.zod";
import { BoxLedgerContainer, useLedgerFilters } from "./BoxLedger.container";
import { ExpenseDrawerContainer } from "./ExpenseDrawer.container";
import { ExpenseFormModalContainer } from "./ExpenseFormModal.container";
import { FundingModalContainer } from "./FundingModal.container";
import { PendingTransfersContainer } from "./PendingTransfers.container";
import { ReturnModalContainer } from "./ReturnModal.container";
import { useCashRights } from "./useCashRights";

/** Lignes d'une impression : une page du serveur, la plus grande permise. */
const PRINT_LINES = 200;

export interface BoxPanelContainerProps {
  boxId: string;
  /** Route de base des dépenses (`/cash/mine` ou `/cash/boxes`) : le tiroir d'une dépense s'y ouvre et s'y referme. */
  expenseBase: string;
  /** Dépense ouverte dans le tiroir (adresse `…/:boxId/expenses/:expenseId`). */
  openExpenseId?: string;
  /** Adresse où revenir en fermant le tiroir ; les filtres du journal sont conservés. */
  onCloseExpense: () => void;
}

/**
 * Une caisse, pour son titulaire comme pour la direction (CA-CAI-007.1, 008.3) : chiffres, alimentations à traiter, dépenses « à
 * compléter » et rejetées, journal filtrable. Les actions suivent les droits : le titulaire saisit une dépense ou une avance et
 * confirme ses alimentations et rend de l'argent ; la direction alimente, annule une alimentation non confirmée, règle le seuil,
 * constate une restitution, confirme ou conteste celles du chef, et clôture la caisse (le contrôle des dépenses est dans le tiroir).
 */
export const BoxPanelContainer = ({ boxId, expenseBase, openExpenseId, onCloseExpense }: BoxPanelContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe } = useApiErrorMessage();
  const { search } = useLocation();
  const { showNotification } = useNotifications();
  const rights = useCashRights();
  const [expenseModal, setExpenseModal] = useState<{ preset?: string } | null>(null);
  const [funding, setFunding] = useState(false);
  const [returning, setReturning] = useState<"return" | "observed" | null>(null);
  const [closing, setClosing] = useState(false);
  const [threshold, setThreshold] = useState(false);
  const [printing, setPrinting] = useState(false);
  const [setBoxThreshold] = useCashBoxesSetThresholdMutation();
  const [closeBox, closeState] = useCashBoxesCloseMutation();

  const { data, isLoading, isError, error, refetch } = useCashBoxesGetQuery({ boxId });
  const { query } = useLedgerFilters(boxId);
  // La feuille imprimée reprend les filtres de l'écran, sur la plus grande page permise.
  const printLines = useCashBoxesLedgerQuery({ ...query, page: 1, pageSize: PRINT_LINES }, { skip: !printing });

  if (isLoading) return <GenericLoaderComponent />;
  if (isError || !data) return <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} />;

  const box: CashBoxResponse = data.cashBox;
  const holder = rights.isHolder(box);
  const open = box.status === "Open";
  const canFund = rights.canFund(box);
  const holderDisabled = box.marks.includes("HolderDisabled");
  const expenseHref = (expenseId: string) => cashExpensePath(expenseBase, box.id, expenseId, search);

  const closeThisBox = async () => {
    try {
      await closeBox({ boxId }).unwrap();
      showNotification({ type: "success", message: t("cash:close.done", { box: `${box.siteCode} / ${box.number}` }) });
      setClosing(false);
    } catch (caught) {
      showNotification({ type: "error", message: describe(caught).message });
    }
  };

  const saveThreshold = async (values: ThresholdFormValues): Promise<unknown> => {
    try {
      const value = values.threshold.trim() === "" ? null : parseThreshold(values.threshold);
      await setBoxThreshold({ boxId, updateCashThresholdRequest: { version: box.version, lowBalanceThreshold: value } }).unwrap();
      showNotification({ type: "success", message: t("cash:threshold.done") });
      setThreshold(false);
      return undefined;
    } catch (caught) {
      return caught;
    }
  };

  return (
    <Stack gap="lg">
      <BoxSummary box={box} viewer={holder ? "holder" : "direction"} />

      <Group gap="sm" role="group" aria-label={t("cash:panel.actions")}>
        {holder && open ? (
          <>
            <Button size="md" leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setExpenseModal({})}>
              {t("cash:panel.addExpense")}
            </Button>
            <Button size="md" variant="default" leftSection={<IconReportMoney size={18} aria-hidden />} onClick={() => setExpenseModal({ preset: "WorkerAdvance" })}>
              {t("cash:panel.addAdvance")}
            </Button>
          </>
        ) : null}
        {holder && open && box.available > 0 ? (
          <Button size="md" variant="default" leftSection={<IconCashOff size={18} aria-hidden />} onClick={() => setReturning("return")}>
            {t("cash:panel.return")}
          </Button>
        ) : null}
        {rights.canManage && open && !holder ? (
          <Button size="md" variant="default" leftSection={<IconEye size={18} aria-hidden />} onClick={() => setReturning("observed")}>
            {t("cash:panel.observedReturn")}
          </Button>
        ) : null}
        {canFund ? (
          holderDisabled ? null : (
            <Button size="md" leftSection={<IconCashPlus size={18} aria-hidden />} onClick={() => setFunding(true)}>
              {t("cash:panel.fund")}
            </Button>
          )
        ) : null}
        {rights.canManage && open ? (
          <Button size="md" variant="default" leftSection={<IconTargetArrow size={18} aria-hidden />} onClick={() => setThreshold(true)}>
            {t("cash:panel.threshold")}
          </Button>
        ) : null}
        {rights.canManage && open && !holder ? (
          <Button size="md" color="red" variant="light" leftSection={<IconLock size={18} aria-hidden />} onClick={() => setClosing(true)}>
            {t("cash:panel.close")}
          </Button>
        ) : null}
        <Button size="md" variant="default" leftSection={<IconPrinter size={18} aria-hidden />} loading={printing} onClick={() => setPrinting(true)}>
          {t("cash:panel.print")}
        </Button>
      </Group>

      {canFund && holderDisabled ? (
        <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
          {t("cash:panel.holderDisabled")}
        </Alert>
      ) : null}
      {!open ? (
        <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
          {t("cash:panel.closed")}
        </Alert>
      ) : null}

      <PendingTransfersContainer box={box} transfers={data.pendingTransfers} />
      <ExpenseShortList title={t("cash:panel.toComplete")} expenses={data.expensesToComplete} href={(expense) => expenseHref(expense.id)} />
      <ExpenseShortList title={t("cash:panel.recentlyRejected")} expenses={data.recentlyRejected} href={(expense) => expenseHref(expense.id)} />

      <BoxLedgerContainer boxId={box.id} expenseBase={expenseBase} />

      {expenseModal ? <ExpenseFormModalContainer box={box} presetCategoryCode={expenseModal.preset} onClose={() => setExpenseModal(null)} /> : null}
      {funding ? <FundingModalContainer box={box} onClose={() => setFunding(false)} /> : null}
      {returning ? <ReturnModalContainer box={box} observed={returning === "observed"} onClose={() => setReturning(null)} /> : null}
      {closing ? (
        <CloseBoxDialog box={box} blockers={data.closureBlockers} loading={closeState.isLoading} onConfirm={() => void closeThisBox()} onCancel={() => setClosing(false)} />
      ) : null}
      {threshold ? (
        <Modal opened onClose={() => setThreshold(false)} title={t("cash:threshold.title", { box: `${box.siteCode} / ${box.number}` })} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
          <ThresholdForm box={box} onSubmit={saveThreshold} onCancel={() => setThreshold(false)} />
        </Modal>
      ) : null}
      {openExpenseId ? <ExpenseDrawerContainer boxId={box.id} expenseId={openExpenseId} onClose={onCloseExpense} /> : null}
      {printing && printLines.isError ? (
        <Alert color="red" variant="light" role="alert" withCloseButton onClose={() => setPrinting(false)} closeButtonLabel={t("common:actions.close")}>
          <Text>{describe(printLines.error).message}</Text>
        </Alert>
      ) : null}
      {printing && printLines.data ? (
        <BoxPrint box={box} lines={printLines.data.items} truncated={printLines.data.totalCount > printLines.data.items.length} onDone={() => setPrinting(false)} />
      ) : null}
    </Stack>
  );
};
