import { Alert, Badge, Button, Group, Modal, Paper, Select, SimpleGrid, Stack, Table, Text, TextInput } from "@mantine/core";
import { DatePickerInput, MonthPickerInput } from "@mantine/dates";
import { IconAlertTriangle, IconFileSpreadsheet } from "@tabler/icons-react";
import { useRef, useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  usePayrollBonusMutation,
  usePayrollDeleteMutation,
  usePayrollFileMutation,
  usePayrollGenerateMutation,
  usePayrollMonthQuery,
  usePayrollPayMutation,
  type PayrollGenerationResponse,
  type PayrollPersonKind,
  type PayrollRow,
  type PayslipResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { formatAmount, formatDateOnly, Ltr, todayDateOnly } from "@chantier-frontend/i18n";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { PayslipDetail } from "../components/PayslipDetail.component";
import { PayslipPrint } from "../components/PayslipPrint.component";
import { parseAmount } from "../types/payrollForm";
import { PayslipFormModalContainer } from "./PayslipFormModal.container";
import { TierPayModalContainer } from "./TierPayModal.container";

const MONTH_PATTERN = /^\d{4}-(0[1-9]|1[0-2])$/;

type Dialog =
  | { kind: "settings" | "form"; row: PayrollRow }
  | { kind: "detail" | "pay" | "delete"; slip: PayslipResponse }
  | { kind: "bonus" };

const Total = ({ label, amount }: { label: string; amount: number }) => (
  <Paper withBorder p="md" component="section" aria-label={label}>
    <Text size="sm" c="dimmed">
      {label}
    </Text>
    <Text size="xl" fw={700}>
      <Ltr>{formatAmount(amount)}</Ltr>
    </Text>
  </Paper>
);

/** Paie d'un mois (dans l'URL) : réglage par ouvrier, fiches, primes et paiements. */
export const PayrollContainer = () => {
  const { t } = useTranslation(["team", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const { params, update } = useUrlFilters();
  const [dialog, setDialog] = useState<Dialog | null>(null);
  const [paidOn, setPaidOn] = useState(todayDateOnly());
  const [bonus, setBonus] = useState("");
  const [bonusError, setBonusError] = useState(false);
  const [generation, setGeneration] = useState<PayrollGenerationResponse | null>(null);
  // Un identifiant par ouverture de la prime : un double appui ne l'ajoute pas deux fois.
  const operationId = useRef("");
  const [generate, generateState] = usePayrollGenerateMutation();
  const [addBonus, bonusState] = usePayrollBonusMutation();
  const [pay, payState] = usePayrollPayMutation();
  const [remove, removeState] = usePayrollDeleteMutation();
  const [download, downloadState] = usePayrollFileMutation();
  const [printing, setPrinting] = useState<PayslipResponse | null>(null);

  const currentMonth = todayDateOnly().slice(0, 7);
  const requested = params.get("month") ?? "";
  const month = MONTH_PATTERN.test(requested) && requested <= currentMonth ? requested : currentMonth;
  const people = params.get("people");
  const kind: PayrollPersonKind | undefined = people === "Worker" || people === "User" ? people : undefined;
  const { currentData: data, isError, error, refetch } = usePayrollMonthQuery({ month, kind });

  const canCreate = can(PERMISSIONS_RESOURCES.PAYROLL, "Create");
  const canUpdate = can(PERMISSIONS_RESOURCES.PAYROLL, "Update");
  const canPay = can("Payroll.Approve");
  const close = () => setDialog(null);

  const run = async (action: () => Promise<unknown>, successMessage: string) => {
    try {
      await action();
      showNotification({ type: "success", message: successMessage });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      close();
    }
  };

  const generateAll = async () => {
    try {
      const result = await generate({ generatePayrollRequest: { month } }).unwrap();
      setGeneration(result);
      showNotification({ type: "success", message: t("team:payroll.generated", { count: result.createdCount }) });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    }
  };

  const confirmBonus = () => {
    const amount = parseAmount(bonus);
    if (!amount) {
      setBonusError(true);
      return;
    }
    void run(
      () => addBonus({ payrollBonusRequest: { month, amount, operationId: operationId.current } }).unwrap(),
      t("team:payroll.bonus.done"),
    );
  };

  // Toutes les fiches non payées du mois, quel que soit le filtre : la prime les touche toutes.
  const unpaidCount = data?.unpaidCount ?? 0;

  const exportExcel = async () => {
    try {
      const url = await download({ month, kind }).unwrap();
      const link = document.createElement("a");
      link.href = url;
      link.download = `paie-${month}.xlsx`;
      link.click();
      URL.revokeObjectURL(url);
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    }
  };

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Group align="flex-end" wrap="wrap">
          <MonthPickerInput
            label={t("team:payroll.month")}
            valueFormat="MMMM YYYY"
            maxDate={todayDateOnly()}
            w={220}
            value={`${month}-01`}
            onChange={(value) => {
              setGeneration(null);
              update({ month: value ? value.slice(0, 7) : null });
            }}
          />
          <Select
            label={t("team:payroll.people.label")}
            allowDeselect={false}
            w={220}
            data={[
              { value: "all", label: t("team:payroll.people.all") },
              { value: "Worker", label: t("team:payroll.people.Worker") },
              { value: "User", label: t("team:payroll.people.User") },
            ]}
            value={kind ?? "all"}
            onChange={(value) => update({ people: value === "all" ? null : value })}
          />
        </Group>
        <Group>
          <Button
            variant="default"
            leftSection={<IconFileSpreadsheet size={18} aria-hidden />}
            loading={downloadState.isLoading}
            onClick={() => void exportExcel()}
          >
            {t("team:payroll.actions.excel")}
          </Button>
          {canCreate ? (
            <Button loading={generateState.isLoading} onClick={() => void generateAll()}>
              {t("team:payroll.actions.generate")}
            </Button>
          ) : null}
          {canUpdate ? (
            <Button
              variant="default"
              disabled={unpaidCount === 0}
              onClick={() => {
                operationId.current = crypto.randomUUID();
                setBonus("");
                setBonusError(false);
                setDialog({ kind: "bonus" });
              }}
            >
              {t("team:payroll.actions.bonus")}
            </Button>
          ) : null}
        </Group>
      </Group>

      {generation && generation.skipped.length > 0 ? (
        <Alert
          color="orange"
          variant="light"
          icon={<IconAlertTriangle aria-hidden />}
          title={t("team:payroll.skippedTitle")}
          withCloseButton
          closeButtonLabel={t("common:actions.close")}
          onClose={() => setGeneration(null)}
        >
          {generation.skipped.map((skip) => (
            <Text key={skip.tierId} size="sm">
              <bdi>{skip.fullName}</bdi>
              {" : "}
              {t(`team:payroll.skip.${skip.reason}`)}
            </Text>
          ))}
        </Alert>
      ) : null}

      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {!data && !isError ? <GenericLoaderComponent /> : null}

      {data ? (
        <>
          <SimpleGrid cols={{ base: 1, sm: 3 }}>
            <Total label={t("team:payroll.totals.total")} amount={data.total} />
            <Total label={t("team:payroll.totals.paid")} amount={data.paid} />
            <Total label={t("team:payroll.totals.remaining")} amount={data.remaining} />
          </SimpleGrid>
          {data.rows.length === 0 ? <GenericEmptyComponent message={t("team:payroll.empty")} /> : null}
          {data.rows.length > 0 ? (
            <Table.ScrollContainer minWidth={960}>
              <Table>
                <Table.Thead>
                  <Table.Tr>
                    <Table.Th>{t("team:payroll.columns.worker")}</Table.Th>
                    <Table.Th>{t("team:payroll.columns.mode")}</Table.Th>
                    <Table.Th>{t("team:payroll.columns.pending")}</Table.Th>
                    <Table.Th title={t("team:payroll.columns.cashAdvanceHelp")}>{t("team:payroll.columns.cashAdvance")}</Table.Th>
                    <Table.Th>{t("team:payroll.columns.net")}</Table.Th>
                    <Table.Th>{t("team:payroll.columns.state")}</Table.Th>
                    <Table.Th>{t("team:payroll.columns.actions")}</Table.Th>
                  </Table.Tr>
                </Table.Thead>
                <Table.Tbody>
                  {data.rows.map((row) => {
                    const slip = row.payslip;
                    const action = (label: string, onClick: () => void, primary = false) => (
                      <Button
                        variant={primary ? "filled" : "default"}
                        size="compact-md"
                        aria-label={t("team:payroll.actionLabel", { action: label, name: row.fullName })}
                        onClick={onClick}
                      >
                        {label}
                      </Button>
                    );
                    return (
                      <Table.Tr key={row.tierId}>
                        <Table.Td fw={700}>
                          <bdi>{row.fullName}</bdi>
                          {row.kind === "User" ? (
                            <Badge color="blue" variant="light" ms="xs">
                              {t("team:payroll.people.userBadge")}
                            </Badge>
                          ) : null}
                          {row.isActive ? null : (
                            <Badge color="gray" variant="light" ms="xs">
                              {t("team:state.inactive")}
                            </Badge>
                          )}
                        </Table.Td>
                        <Table.Td>
                          {row.mode ? t(`team:payroll.mode.${row.mode}`) : <Badge color="orange" variant="light">{t("team:payroll.notConfigured")}</Badge>}
                          {row.mode === "Monthly" && row.monthlySalary !== null ? (
                            <Text size="sm">
                              <Ltr>{formatAmount(row.monthlySalary)}</Ltr>
                            </Text>
                          ) : null}
                        </Table.Td>
                        <Table.Td>
                          {row.mode === "PerTask" && row.pendingTaskCount > 0 ? (
                            <>
                              <Text size="sm">
                                {t("team:payroll.pending", { count: row.pendingTaskCount })}
                                {" · "}
                                <Ltr>{formatAmount(row.pendingAmount)}</Ltr>
                              </Text>
                              {row.missingRateCount > 0 ? (
                                <Text size="sm" c="orange">
                                  {t("team:payroll.missingRate", { count: row.missingRateCount })}
                                </Text>
                              ) : null}
                            </>
                          ) : (
                            "—"
                          )}
                        </Table.Td>
                        <Table.Td>{row.cashAdvanceAmount > 0 ? <Ltr>{formatAmount(row.cashAdvanceAmount)}</Ltr> : "—"}</Table.Td>
                        <Table.Td fw={700}>{slip ? <Ltr>{formatAmount(slip.netAmount)}</Ltr> : "—"}</Table.Td>
                        <Table.Td>
                          {!slip ? (
                            <Badge color="gray" variant="light" size="lg">
                              {t("team:payroll.state.none")}
                            </Badge>
                          ) : (
                            <Badge color={slip.isPaid ? "green" : "orange"} variant="light" size="lg" tt="none">
                              {slip.isPaid ? t("team:payroll.state.paid", { date: formatDateOnly(slip.paidOn) }) : t("team:payroll.state.unpaid")}
                            </Badge>
                          )}
                        </Table.Td>
                        <Table.Td>
                          <Group gap="xs">
                            {canUpdate ? action(t("team:payroll.actions.settings"), () => setDialog({ kind: "settings", row })) : null}
                            {!slip && row.mode && canCreate ? action(t("team:payroll.actions.create"), () => setDialog({ kind: "form", row }), true) : null}
                            {slip ? action(t("team:payroll.actions.detail"), () => setDialog({ kind: "detail", slip })) : null}
                            {slip ? action(t("team:payroll.actions.pdf"), () => setPrinting(slip)) : null}
                            {slip && !slip.isPaid && canUpdate ? action(t("common:actions.edit"), () => setDialog({ kind: "form", row })) : null}
                            {slip && !slip.isPaid && canPay
                              ? action(
                                  t("team:payroll.actions.pay"),
                                  () => {
                                    setPaidOn(todayDateOnly());
                                    setDialog({ kind: "pay", slip });
                                  },
                                  true,
                                )
                              : null}
                            {slip && !slip.isPaid && canUpdate ? action(t("team:payroll.actions.delete"), () => setDialog({ kind: "delete", slip })) : null}
                          </Group>
                        </Table.Td>
                      </Table.Tr>
                    );
                  })}
                </Table.Tbody>
              </Table>
            </Table.ScrollContainer>
          ) : null}
        </>
      ) : null}

      {dialog?.kind === "settings" ? (
        <TierPayModalContainer
          tierId={dialog.row.tierId}
          name={dialog.row.fullName}
          month={month}
          monthlySlip={dialog.row.payslip?.mode === "Monthly"}
          monthlyOnly={dialog.row.kind === "User"}
          onClose={close}
        />
      ) : null}
      {dialog?.kind === "form" ? <PayslipFormModalContainer row={dialog.row} month={month} onClose={close} /> : null}

      {dialog?.kind === "detail" ? (
        <Modal opened size="xl" onClose={close} title={t("team:payroll.detail.title", { name: dialog.slip.fullName })}>
          <Stack gap="md">
            <PayslipDetail payslip={dialog.slip} />
            <Group justify="flex-end">
              <Button onClick={() => setPrinting(dialog.slip)}>{t("team:payroll.actions.pdf")}</Button>
            </Group>
          </Stack>
        </Modal>
      ) : null}

      {dialog?.kind === "pay" ? (
        <Modal opened onClose={close} title={t("team:payroll.pay.title", { name: dialog.slip.fullName })}>
          <Stack gap="md">
            <Text>{t("team:payroll.pay.message", { amount: formatAmount(dialog.slip.netAmount) })}</Text>
            <DatePickerInput
              label={t("team:payroll.pay.date")}
              required
              maxDate={todayDateOnly()}
              valueFormat="DD/MM/YYYY"
              value={paidOn}
              onChange={(value) => setPaidOn(value ?? todayDateOnly())}
            />
            <Group justify="flex-end">
              <Button variant="default" onClick={close}>
                {t("common:actions.cancel")}
              </Button>
              <Button
                loading={payState.isLoading}
                onClick={() =>
                  void run(
                    () => pay({ payslipId: dialog.slip.id, payPayslipRequest: { version: dialog.slip.version, paidOn } }).unwrap(),
                    t("team:payroll.pay.done"),
                  )
                }
              >
                {t("team:payroll.pay.confirm")}
              </Button>
            </Group>
          </Stack>
        </Modal>
      ) : null}

      {dialog?.kind === "bonus" ? (
        <Modal opened onClose={close} title={t("team:payroll.bonus.title")}>
          <Stack gap="md">
            <TextInput
              label={t("team:payroll.bonus.amount")}
              description={t("team:payroll.bonus.help", { count: unpaidCount })}
              required
              inputMode="decimal"
              dir="ltr"
              value={bonus}
              onChange={(event) => {
                setBonus(event.currentTarget.value);
                setBonusError(false);
              }}
              error={bonusError ? t("team:payroll.errors.amount") : undefined}
            />
            <Group justify="flex-end">
              <Button variant="default" onClick={close}>
                {t("common:actions.cancel")}
              </Button>
              <Button loading={bonusState.isLoading} onClick={confirmBonus}>
                {t("team:payroll.bonus.confirm")}
              </Button>
            </Group>
          </Stack>
        </Modal>
      ) : null}

      {printing ? <PayslipPrint payslip={printing} onDone={() => setPrinting(null)} /> : null}

      <GenericConfirmDialogComponent
        opened={dialog?.kind === "delete"}
        danger
        title={t("team:payroll.delete.title")}
        message={t("team:payroll.delete.message", { name: dialog?.kind === "delete" ? dialog.slip.fullName : "" })}
        confirmLabel={t("team:payroll.actions.delete")}
        loading={removeState.isLoading}
        onCancel={close}
        onConfirm={() =>
          dialog?.kind === "delete" && void run(() => remove({ payslipId: dialog.slip.id }).unwrap(), t("team:payroll.delete.done"))
        }
      />
    </Stack>
  );
};
