import { Badge, Group, Paper, SimpleGrid, Stack, Text, Title } from "@mantine/core";
import { IconAlertOctagon } from "@tabler/icons-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import type { CashBoxResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, formatDateTime, Ltr, useLanguage } from "@chantier-frontend/i18n";

import { siteLabel } from "../types/cashTypes";
import { BoxMarkBadges } from "./CashBadges.component";

const Figure = ({ label, children }: { label: string; children: ReactNode }) => (
  <Stack gap={2}>
    <Text size="sm" c="dimmed">
      {label}
    </Text>
    <Text fw={700}>{children}</Text>
  </Stack>
);

export interface BoxSummaryProps {
  box: CashBoxResponse;
  /** Le titulaire lit son solde comme une enveloppe (« à vous rembourser ») ; la direction, comme un contrôle. */
  viewer: "holder" | "direction";
  /** Titre de niveau 2 ou 3 selon la page : défaut niveau 2. */
  headingOrder?: 2 | 3;
}

/**
 * Chiffres d'une caisse, tous donnés par le serveur (le client n'additionne rien) : solde en grand, disponible quand une restitution
 * est en attente, alimentations à confirmer, reçu, rendu, dépensé, à contrôler, rejeté, dernière opération reçue. Un solde négatif
 * est dit en toutes lettres, jamais par le seul signe moins (CA-CAI-007.2).
 */
export const BoxSummary = ({ box, viewer, headingOrder = 2 }: BoxSummaryProps) => {
  const { t } = useTranslation("cash");
  const { language } = useLanguage();
  const label = siteLabel(box, language);
  const negative = box.balance < 0;
  const lastOperation = formatDateTime(box.lastHolderOperationAt);

  return (
    <Paper withBorder radius="lg" p="md" component="section" aria-label={t("summary.aria", { site: box.siteCode })}>
      <Stack gap="md">
        <Group justify="space-between" align="flex-start" wrap="wrap">
          <Stack gap={2}>
            <Title order={headingOrder} size="h3">
              <bdi>{label}</bdi>
            </Title>
            <Text c="dimmed">
              <Ltr>
                {box.siteCode} / {box.number}
              </Ltr>
              {" · "}
              {t("summary.holder", { name: box.holderName })}
              {" · "}
              {t("summary.openedOn", { date: formatDateOnly(box.openedOn) ?? "" })}
            </Text>
          </Stack>
          <Badge color={box.status === "Open" ? "green" : "gray"} variant="light" size="lg" tt="none">
            {t(`boxStatus.${box.status}`)}
          </Badge>
        </Group>

        <Stack gap={2}>
          <Text size="sm" c="dimmed">
            {t("summary.balance")}
          </Text>
          <Text fz={32} fw={800} c={negative ? "red.8" : undefined} aria-live="polite">
            <Ltr>{formatAmount(box.balance)}</Ltr>
          </Text>
          {negative ? (
            <Group gap={6} role="status">
              <IconAlertOctagon size={18} color="var(--mantine-color-red-8)" aria-hidden />
              <Text c="red.8" fw={600}>
                {viewer === "holder" ? t("summary.negativeHolder", { amount: formatAmount(box.balance) }) : t("summary.negativeDirection")}
              </Text>
            </Group>
          ) : null}
        </Stack>

        <BoxMarkBadges marks={box.marks} />

        <SimpleGrid cols={{ base: 2, sm: 3, md: 4 }} spacing="md">
          <Figure label={t("summary.available")}>
            <Ltr>{formatAmount(box.available)}</Ltr>
          </Figure>
          {box.pendingFundingAmount > 0 ? (
            <Figure label={t("summary.pendingFunding")}>
              <Ltr>{formatAmount(box.pendingFundingAmount)}</Ltr>
            </Figure>
          ) : null}
          <Figure label={t("summary.received")}>
            <Ltr>{formatAmount(box.receivedAmount)}</Ltr>
          </Figure>
          <Figure label={t("summary.returned")}>
            <Ltr>{formatAmount(box.returnedAmount)}</Ltr>
          </Figure>
          <Figure label={t("summary.spent")}>
            <Ltr>{formatAmount(box.spentAmount)}</Ltr>
          </Figure>
          <Figure label={t("summary.toControl")}>
            {t("summary.toControlValue", { count: box.toControlCount })}
            {" · "}
            <Ltr>{formatAmount(box.toControlAmount)}</Ltr>
          </Figure>
          <Figure label={t("summary.rejected")}>
            <Ltr>{formatAmount(box.rejectedAmount)}</Ltr>
          </Figure>
          {box.lowBalanceThreshold !== null ? (
            <Figure label={t("summary.threshold")}>
              <Ltr>{formatAmount(box.lowBalanceThreshold)}</Ltr>
            </Figure>
          ) : null}
          <Figure label={t("summary.lastOperation")}>{lastOperation ? <Ltr>{lastOperation}</Ltr> : t("summary.noOperation")}</Figure>
        </SimpleGrid>
      </Stack>
    </Paper>
  );
};
