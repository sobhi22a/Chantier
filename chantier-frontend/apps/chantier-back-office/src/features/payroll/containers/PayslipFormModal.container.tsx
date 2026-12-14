import { Alert, Button, Group, Modal, Stack, Text, TextInput } from "@mantine/core";
import { IconInfoCircle } from "@tabler/icons-react";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { usePayrollCreateMutation, usePayrollUpdateMutation, type PayrollRow, type PayslipResponse } from "@chantier-frontend/api-core";
import { formatAmount } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { amountText, parseDays, parseOptionalAmount } from "../types/payrollForm";

export interface PayslipFormModalContainerProps {
  row: PayrollRow;
  month: string;
  onClose: () => void;
}

/** Établir ou modifier la fiche du mois ; le serveur calcule les montants. */
export const PayslipFormModalContainer = ({ row, month, onClose }: PayslipFormModalContainerProps) => {
  const { t } = useTranslation(["team", "common"]);
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState<PayslipResponse | null>(row.payslip);
  const [days, setDays] = useState(
    amountText(row.payslip ? row.payslip.absenceDays : row.attendanceAbsenceDays || undefined),
  );
  const [bonus, setBonus] = useState(amountText(row.payslip?.bonus));
  const [deduction, setDeduction] = useState(amountText(row.payslip?.deduction));
  const [note, setNote] = useState(row.payslip?.note ?? "");
  const [invalid, setInvalid] = useState({ days: false, bonus: false, deduction: false });
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [create, createState] = usePayrollCreateMutation();
  const [update, updateState] = usePayrollUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;

  const mode = edited?.mode ?? row.mode;
  const base = edited?.baseSalary ?? row.monthlySalary ?? 0;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    const absenceDays = mode === "Monthly" ? parseDays(days) : 0;
    const bonusValue = parseOptionalAmount(bonus);
    const deductionValue = parseOptionalAmount(deduction);
    setInvalid({ days: absenceDays === null, bonus: bonusValue === null, deduction: deductionValue === null });
    if (absenceDays === null || bonusValue === null || deductionValue === null) return;
    setSubmitError(null);
    const body = { absenceDays, bonus: bonusValue, deduction: deductionValue, note: note.trim() === "" ? null : note.trim() };
    try {
      if (edited) await update({ payslipId: edited.id, updatePayslipRequest: { version: edited.version, ...body } }).unwrap();
      else await create({ createPayslipRequest: { tierId: row.tierId, month, ...body } }).unwrap();
      showNotification({ type: "success", message: t("team:payroll.slip.saved") });
      onClose();
    } catch (error) {
      setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t(edited ? "team:payroll.slip.editTitle" : "team:payroll.slip.createTitle", { name: row.fullName })}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<PayslipResponse>
            error={submitError}
            generalTitle={t("team:payroll.generalError")}
            conflict={{
              title: t("team:payroll.conflictTitle"),
              message: () => t("team:payroll.conflictMessage"),
              reloadLabel: t("common:actions.reload"),
              onReload: (fresh) => {
                setEdited(fresh);
                setSubmitError(null);
              },
            }}
          />
          {mode === "Monthly" ? (
            <>
              <Text>{t("team:payroll.slip.base", { amount: formatAmount(base) })}</Text>
              <TextInput
                label={t("team:payroll.slip.absenceDays")}
                description={`${t("team:payroll.slip.absenceHelp")} ${t("team:attendance.fromAttendance", { days: row.attendanceAbsenceDays })}`}
                inputMode="decimal"
                dir="ltr"
                value={days}
                onChange={(event) => setDays(event.currentTarget.value)}
                error={invalid.days ? t("team:payroll.errors.days") : undefined}
              />
            </>
          ) : (
            <Alert color="blue" variant="light" icon={<IconInfoCircle aria-hidden />}>
              {edited
                ? t("team:payroll.slip.tasksKept")
                : t("team:payroll.slip.tasksToPay", { count: row.pendingTaskCount, amount: formatAmount(row.pendingAmount) })}
            </Alert>
          )}
          <TextInput
            label={t("team:payroll.slip.bonus")}
            inputMode="decimal"
            dir="ltr"
            value={bonus}
            onChange={(event) => setBonus(event.currentTarget.value)}
            error={invalid.bonus ? t("team:payroll.errors.amount") : undefined}
          />
          <TextInput
            label={t("team:payroll.slip.deduction")}
            description={t("team:payroll.slip.deductionHelp")}
            inputMode="decimal"
            dir="ltr"
            value={deduction}
            onChange={(event) => setDeduction(event.currentTarget.value)}
            error={invalid.deduction ? t("team:payroll.errors.amount") : undefined}
          />
          <TextInput label={t("team:payroll.slip.note")} maxLength={200} value={note} onChange={(event) => setNote(event.currentTarget.value)} />
          <Group justify="flex-end">
            <Button variant="default" onClick={onClose} disabled={isSaving}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSaving}>
              {edited ? t("common:actions.save") : t("team:payroll.actions.create")}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
