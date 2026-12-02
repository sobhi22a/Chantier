import { Anchor, Group, Paper, Stack, Text } from "@mantine/core";
import { Link } from "react-router-dom";
import { useTranslation } from "react-i18next";

import type { CashLedgerLine } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, Ltr, pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";

import { ExpenseMarkBadges, LedgerStatusBadge } from "./CashBadges.component";

export interface LedgerListProps {
  lines: readonly CashLedgerLine[];
  /** Adresse de la dépense d'une ligne (tiroir) ; une alimentation n'a pas de fiche propre. */
  expenseHref?: (line: CashLedgerLine) => string;
}

const signed = (effect: number): string => (effect > 0 ? `+${formatAmount(effect)}` : formatAmount(effect));

/**
 * Journal d'une caisse (CA-CAI-007.1, 008.3) : date, numéro, nature, catégorie, montant signé, statut en icône ET texte, marques,
 * solde après la ligne. Tout vient du serveur : le solde après chaque ligne est calculé sur le journal complet, avant filtres.
 * Une ligne par bloc plutôt qu'un tableau : lisible sur un navigateur de téléphone et à l'impression.
 */
export const LedgerList = ({ lines, expenseHref }: LedgerListProps) => {
  const { t } = useTranslation("cash");
  const { language } = useLanguage();

  return (
    <Stack component="ul" gap="xs" m={0} p={0} style={{ listStyle: "none" }} aria-label={t("ledger.aria")}>
      {lines.map((line) => {
        const category = line.categoryNameFr ? pickLocalizedName({ name: line.categoryNameFr, nameAr: line.categoryNameAr }, language) : null;
        const counted = line.effect !== 0;
        const number = <Ltr>{line.number}</Ltr>;
        return (
          <Paper key={`${line.kind}-${line.id}`} component="li" withBorder radius="md" p="sm">
            <Group justify="space-between" align="flex-start" wrap="wrap" gap="sm">
              <Stack gap={2} style={{ flex: "1 1 14rem" }}>
                <Group gap="xs" wrap="wrap">
                  <Text fw={700}>
                    {line.kind === "Expense" && expenseHref ? (
                      <Anchor component={Link} to={expenseHref(line)} aria-label={t("ledger.open", { number: line.number })}>
                        {number}
                      </Anchor>
                    ) : (
                      number
                    )}
                  </Text>
                  <Text>{t(`ledger.kind.${line.kind}`)}</Text>
                  <Text c="dimmed" size="sm">
                    <Ltr>{formatDateOnly(line.date) ?? ""}</Ltr>
                  </Text>
                </Group>
                {category || line.beneficiaryName ? (
                  <Text size="sm">
                    {category}
                    {category && line.beneficiaryName ? " · " : null}
                    {line.beneficiaryName ? <bdi>{line.beneficiaryName}</bdi> : null}
                  </Text>
                ) : null}
                <ExpenseMarkBadges marks={line.marks} />
              </Stack>
              <Stack gap={2} align="flex-end">
                <Text fw={700} c={counted ? undefined : "dimmed"} td={counted ? undefined : "line-through"}>
                  <Ltr>{counted ? signed(line.effect) : formatAmount(line.amount)}</Ltr>
                </Text>
                {counted ? null : (
                  <Text size="xs" c="dimmed">
                    {t("ledger.noEffect")}
                  </Text>
                )}
                <LedgerStatusBadge status={line.status} />
                <Text size="sm" c="dimmed">
                  {t("ledger.balanceAfter")} <Ltr>{formatAmount(line.balanceAfter)}</Ltr>
                </Text>
              </Stack>
            </Group>
          </Paper>
        );
      })}
    </Stack>
  );
};
