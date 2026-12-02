import { Anchor, Group, Paper, Stack, Text, Title } from "@mantine/core";
import { Link } from "react-router-dom";
import { useTranslation } from "react-i18next";

import type { CashExpenseResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, Ltr, pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";

import { useReasonLabel } from "../containers/useReasonLabel";
import { ExpenseMarkBadges, ExpenseStatusBadge } from "./CashBadges.component";

export interface ExpenseShortListProps {
  title: string;
  expenses: readonly CashExpenseResponse[];
  href: (expense: CashExpenseResponse) => string;
}

/**
 * Dépenses à signaler en tête de la caisse : « À compléter » (le contrôleur attend un complément) et rejetées récemment avec leur
 * motif (CA-CAI-007.1). Le montant d'une dépense rejetée est revenu au solde : le chef le doit (Q-CAI-04).
 */
export const ExpenseShortList = ({ title, expenses, href }: ExpenseShortListProps) => {
  const { t } = useTranslation("cash");
  const { language } = useLanguage();
  const reasonLabel = useReasonLabel();
  if (expenses.length === 0) return null;

  return (
    <Stack gap="xs" component="section" aria-label={title}>
      <Title order={3} size="h4">
        {title}
      </Title>
      <Stack component="ul" gap="xs" m={0} p={0} style={{ listStyle: "none" }}>
        {expenses.map((expense) => (
          <Paper key={expense.id} component="li" withBorder radius="md" p="sm">
            <Group justify="space-between" align="flex-start" wrap="wrap">
              <Stack gap={2}>
                <Group gap="xs">
                  <Anchor component={Link} to={href(expense)} fw={700} aria-label={t("ledger.open", { number: expense.number })}>
                    <Ltr>{expense.number}</Ltr>
                  </Anchor>
                  <Text size="sm" c="dimmed">
                    <Ltr>{formatDateOnly(expense.date) ?? ""}</Ltr>
                  </Text>
                </Group>
                <Text size="sm">{pickLocalizedName({ name: expense.categoryNameFr, nameAr: expense.categoryNameAr }, language)}</Text>
                {expense.review?.reasonCode || expense.review?.note ? (
                  <Text size="sm" c="red.8">
                    {expense.review.reasonCode ? reasonLabel("expenseRejection", expense.review.reasonCode) : null}
                    {expense.review.note ? (
                      <>
                        {" "}
                        <bdi>{expense.review.note}</bdi>
                      </>
                    ) : null}
                  </Text>
                ) : null}
                <ExpenseMarkBadges marks={expense.marks} />
              </Stack>
              <Stack gap={2} align="flex-end">
                <Text fw={700}>
                  <Ltr>{formatAmount(expense.amount)}</Ltr>
                </Text>
                <ExpenseStatusBadge status={expense.status} />
              </Stack>
            </Group>
          </Paper>
        ))}
      </Stack>
    </Stack>
  );
};
