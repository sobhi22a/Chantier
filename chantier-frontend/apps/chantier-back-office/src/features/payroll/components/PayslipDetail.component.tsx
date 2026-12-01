import { Group, Stack, Table, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";

import type { PayslipResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, formatNumber, Ltr, pickLocalizedName, QuantityText, useLanguage } from "@chantier-frontend/i18n";

const Line = ({ label, amount, strong }: { label: string; amount: number; strong?: boolean }) => (
  <Group justify="space-between" wrap="nowrap">
    <Text fw={strong ? 700 : undefined}>{label}</Text>
    <Text fw={strong ? 700 : undefined}>
      <Ltr>{formatAmount(amount)}</Ltr>
    </Text>
  </Group>
);

/** Fiche de paie : calcul du net puis tâches payées, chantier par chantier. */
export const PayslipDetail = ({ payslip }: { payslip: PayslipResponse }) => {
  const { t } = useTranslation("team");
  const { language } = useLanguage();

  return (
    <Stack gap="md">
      <Stack gap={4}>
        {payslip.mode === "Monthly" ? (
          <>
            <Line label={t("payroll.detail.base")} amount={payslip.baseSalary} />
            <Line label={t("payroll.detail.absence", { days: formatNumber(payslip.absenceDays) })} amount={-payslip.absenceAmount} />
          </>
        ) : (
          <Line label={t("payroll.detail.tasks", { count: payslip.lines.length })} amount={payslip.taskAmount} />
        )}
        <Line label={t("payroll.detail.bonus")} amount={payslip.bonus} />
        <Line label={t("payroll.detail.deduction")} amount={-payslip.deduction} />
        <Line label={t("payroll.detail.net")} amount={payslip.netAmount} strong />
      </Stack>
      {payslip.note ? (
        <Text size="sm">
          <bdi>{payslip.note}</bdi>
        </Text>
      ) : null}
      <Text size="sm" c="dimmed">
        {payslip.isPaid
          ? t("payroll.detail.paid", { date: formatDateOnly(payslip.paidOn), name: payslip.paidByName ?? "—" })
          : t("payroll.detail.unpaid", { name: payslip.createdByName ?? "—" })}
      </Text>
      {payslip.lines.length > 0 ? (
        <Table.ScrollContainer minWidth={760}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("payroll.detail.columns.site")}</Table.Th>
                <Table.Th>{t("tasks.columns.number")}</Table.Th>
                <Table.Th>{t("tasks.columns.trade")}</Table.Th>
                <Table.Th>{t("tasks.columns.date")}</Table.Th>
                <Table.Th>{t("tasks.columns.quantity")}</Table.Th>
                <Table.Th>{t("payroll.detail.columns.price")}</Table.Th>
                <Table.Th>{t("payroll.detail.columns.progress")}</Table.Th>
                <Table.Th>{t("payroll.detail.columns.percent")}</Table.Th>
                <Table.Th>{t("payroll.detail.columns.amount")}</Table.Th>
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {payslip.lines.map((line) => (
                <Table.Tr key={line.taskId}>
                  <Table.Td>
                    <bdi>{line.siteName}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <Ltr>{line.taskNumber}</Ltr>
                  </Table.Td>
                  <Table.Td>
                    <bdi>{pickLocalizedName({ name: line.tradeNameFr, nameAr: line.tradeNameAr }, language)}</bdi>
                  </Table.Td>
                  <Table.Td>{formatDateOnly(line.completedOn)}</Table.Td>
                  <Table.Td>
                    <QuantityText quantity={line.quantity} />
                  </Table.Td>
                  <Table.Td>
                    <Ltr>{formatAmount(line.unitPrice)}</Ltr>
                  </Table.Td>
                  <Table.Td>{t("tasks.percent", { value: line.progress })}</Table.Td>
                  <Table.Td>{t("tasks.percent", { value: line.percent })}</Table.Td>
                  <Table.Td>
                    <Ltr>{formatAmount(line.amount)}</Ltr>
                  </Table.Td>
                </Table.Tr>
              ))}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      ) : null}
    </Stack>
  );
};
