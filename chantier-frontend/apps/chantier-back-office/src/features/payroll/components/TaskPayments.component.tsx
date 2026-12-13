import { Alert, Badge, Checkbox, Group, Paper, Stack, Text, TextInput, Title } from "@mantine/core";
import { IconInfoCircle } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";

import type { PayrollTaskResponse, PayrollTasksResponse } from "@chantier-frontend/api-core";
import {
  formatAmount,
  formatDateOnly,
  Ltr,
  pickLocalizedName,
  QuantityText,
  useLanguage,
  useQuantityFormatter,
  ZoneLabel,
} from "@chantier-frontend/i18n";

import { availablePercent, type TaskChoice, type TaskChoiceErrors, type TaskChoices } from "../types/payrollForm";

/** `2026-10` → `10/2026`. */
const monthText = (month: string) => month.split("-").reverse().join("/");

export interface TaskPaymentsProps {
  data: PayrollTasksResponse;
  /** La fiche du mois est au salaire : aucune tâche ne peut y aller. */
  monthlySlip: boolean;
  choices: TaskChoices;
  errors: TaskChoiceErrors;
  /** Droit de saisir l'avancement d'un travail. */
  canSetProgress: boolean;
  onChange: (task: PayrollTaskResponse, changes: Partial<TaskChoice>) => void;
}

const History = ({ task }: { task: PayrollTaskResponse }) => {
  const { t } = useTranslation("team");

  if (task.history.length === 0) return null;
  return (
    <Stack gap={2} component="ul" m={0} ps="md" aria-label={t("payroll.taskPay.history", { number: task.taskNumber })}>
      {task.history.map((payment) => (
        <Text key={payment.payslipId} component="li" size="sm">
          {t("payroll.taskPay.historyLine", {
            month: monthText(payment.month),
            percent: payment.percent,
            progress: payment.progress,
            price: formatAmount(payment.unitPrice),
            amount: formatAmount(payment.amount),
          })}
          {" · "}
          {payment.paidOn
            ? t("payroll.taskPay.historyPaid", { date: formatDateOnly(payment.paidOn), name: payment.paidByName ?? "—" })
            : t("payroll.taskPay.historyPending")}
        </Text>
      ))}
    </Stack>
  );
};

const Summary = ({ task }: { task: PayrollTaskResponse }) => {
  const { t } = useTranslation("team");
  const { language } = useLanguage();

  return (
    <Stack gap={2}>
      <Text size="sm">
        <bdi>{task.siteName}</bdi>
        {" · "}
        <ZoneLabel zone={task.zone} />
      </Text>
      <Group gap="xs">
        <Text size="sm">
          <bdi>{pickLocalizedName({ name: task.tradeNameFr, nameAr: task.tradeNameAr }, language)}</bdi>
          {" · "}
          <QuantityText quantity={task.quantity} />
        </Text>
        <Badge color={task.status === "Done" ? "green" : "gray"} variant="light" tt="none">
          {t(`tasks.status.${task.status}`)}
          {" · "}
          {t("tasks.percent", { value: task.progress })}
        </Badge>
        {task.isPaid ? (
          <Badge color="green" tt="none">
            {t("tasks.paid")}
          </Badge>
        ) : null}
        {!task.isPaid && task.paidPercent > 0 ? (
          <Badge color="orange" tt="none">
            {t("tasks.paidPartial", { value: task.paidPercent })}
          </Badge>
        ) : null}
      </Group>
    </Stack>
  );
};

/** Tâches d'un ouvrier : celles à mettre sur la fiche du mois (prix, avancement, part payée) et l'historique des paiements. */
export const TaskPayments = ({ data, monthlySlip, choices, errors, canSetProgress, onChange }: TaskPaymentsProps) => {
  const { t } = useTranslation("team");
  const { unitName } = useQuantityFormatter();
  const open = data.items.filter((task) => !task.isPaid);
  const paid = data.items.filter((task) => task.isPaid);
  const locked = data.slipIsPaid || monthlySlip;
  const notice = () => {
    if (data.slipIsPaid) return t("payroll.taskPay.locked");
    return monthlySlip ? t("payroll.taskPay.monthlySlip") : t("payroll.taskPay.help");
  };

  return (
    <Stack gap="sm">
      <Title order={3} size="h4">
        {t("payroll.taskPay.title", { month: monthText(data.month) })}
      </Title>
      <Alert color="blue" variant="light" icon={<IconInfoCircle aria-hidden />}>
        {notice()}
      </Alert>
      {open.length === 0 ? <Text size="sm">{t("payroll.taskPay.empty")}</Text> : null}
      {open.map((task) => {
        const choice = choices[task.taskId];
        const found = errors[task.taskId];
        const number = task.taskNumber;
        const remaining = availablePercent(100, task.otherPercent);
        const finished = task.status === "Done" || task.status === "Accepted";
        return (
          <Paper key={task.taskId} withBorder p="sm" component="section" aria-label={number}>
            <Stack gap="xs">
              <Checkbox
                size="md"
                fw={700}
                label={t("payroll.taskPay.select", { number })}
                checked={choice.selected}
                disabled={locked || remaining === 0}
                onChange={(event) => onChange(task, { selected: event.currentTarget.checked })}
              />
              <Summary task={task} />
              {remaining === 0 ? (
                <Text size="sm" c="dimmed">
                  {t("payroll.taskPay.nothingLeft")}
                </Text>
              ) : null}
              {choice.selected && !locked ? (
                <Group align="flex-start" wrap="wrap" gap="xs">
                  <TextInput
                    label={t("payroll.taskPay.price", { unit: unitName(task.quantity.unit), number })}
                    inputMode="decimal"
                    dir="ltr"
                    w={220}
                    value={choice.price}
                    onChange={(event) => onChange(task, { price: event.currentTarget.value })}
                    error={found?.price ? t("payroll.errors.amount") : undefined}
                  />
                  <TextInput
                    label={t("payroll.taskPay.progress", { number })}
                    inputMode="numeric"
                    dir="ltr"
                    w={180}
                    disabled={finished || !canSetProgress}
                    value={choice.progress}
                    onChange={(event) => onChange(task, { progress: event.currentTarget.value })}
                    error={found?.progress ? t("payroll.taskPay.errors.progress") : undefined}
                  />
                  <TextInput
                    label={t("payroll.taskPay.percent", { number })}
                    inputMode="numeric"
                    dir="ltr"
                    w={220}
                    value={choice.percent}
                    onChange={(event) => onChange(task, { percent: event.currentTarget.value })}
                    error={found?.percent !== undefined ? t("payroll.taskPay.errors.percent", { max: found.percent }) : undefined}
                  />
                </Group>
              ) : null}
              {task.onPayslip ? (
                <Text size="sm" fw={700}>
                  {t("payroll.taskPay.onSlip", { amount: formatAmount(task.onPayslip.amount) })}
                </Text>
              ) : null}
              <History task={task} />
            </Stack>
          </Paper>
        );
      })}
      {paid.length > 0 ? (
        <>
          <Title order={4} size="h5">
            {t("payroll.taskPay.paidTitle")}
          </Title>
          {paid.map((task) => (
            <Paper key={task.taskId} withBorder p="sm" component="section" aria-label={task.taskNumber}>
              <Stack gap="xs">
                <Text fw={700}>
                  <Ltr>{task.taskNumber}</Ltr>
                </Text>
                <Summary task={task} />
                <History task={task} />
              </Stack>
            </Paper>
          ))}
        </>
      ) : null}
    </Stack>
  );
};
