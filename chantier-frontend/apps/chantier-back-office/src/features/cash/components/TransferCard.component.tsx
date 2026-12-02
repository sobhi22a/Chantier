import { Group, Paper, Stack, Text } from "@mantine/core";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import type { CashTransferResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, formatDateTime, Ltr } from "@chantier-frontend/i18n";

import { useReasonLabel } from "../containers/useReasonLabel";
import { ExpenseMarkBadges, TransferStatusBadge } from "./CashBadges.component";

export interface TransferCardProps {
  transfer: CashTransferResponse;
  /** Boutons de l'action permise (« J'ai reçu », « Contester », « Annuler ») : absents quand le rôle n'y a pas droit. */
  actions?: ReactNode;
}

/**
 * Une alimentation à traiter : montant en grand, « Remis par [nom] le JJ/MM/AAAA » (CA-CAI-002.2), mode, référence, remarque, et la
 * contestation du chef quand il y en a une. Le solde ne change qu'à la confirmation du titulaire (H-CAI-02).
 */
export const TransferCard = ({ transfer, actions }: TransferCardProps) => {
  const { t } = useTranslation("cash");
  const reasonLabel = useReasonLabel();
  const dispute = transfer.dispute;

  return (
    <Paper withBorder radius="md" p="md" component="li" aria-label={t("transfer.aria", { number: transfer.number })}>
      <Stack gap="xs">
        <Group justify="space-between" align="flex-start" wrap="wrap">
          <Stack gap={2}>
            <Group gap="xs">
              <Text fw={700}>
                <Ltr>{transfer.siteCode} / {transfer.number}</Ltr>
              </Text>
              <TransferStatusBadge status={transfer.status} />
            </Group>
            <Text fz={24} fw={800}>
              <Ltr>{formatAmount(transfer.amount)}</Ltr>
            </Text>
          </Stack>
          {actions ? <Group gap="xs">{actions}</Group> : null}
        </Group>
        <Text>
          {t(transfer.kind === "Return" ? "transfer.returnedBy" : "transfer.handedBy", { name: transfer.createdByName ?? "—", date: formatDateOnly(transfer.date) ?? "" })}
          {transfer.observedByDirection ? ` · ${t("transfer.observed")}` : ""}
          {" · "}
          {t(`paymentMode.${transfer.paymentMode}`)}
          {transfer.reference ? (
            <>
              {" · "}
              <Ltr>{transfer.reference}</Ltr>
            </>
          ) : null}
        </Text>
        {transfer.note ? (
          <Text size="sm">
            <bdi>{transfer.note}</bdi>
          </Text>
        ) : null}
        <ExpenseMarkBadges marks={transfer.marks} />
        {dispute ? (
          <Text size="sm" c="red.8" role="note">
            {t("transfer.disputed", {
              reason: reasonLabel("fundingDispute", dispute.reasonCode),
              name: dispute.byName ?? "—",
              date: formatDateTime(dispute.at) ?? "",
            })}
            {dispute.receivedAmount !== null ? (
              <>
                {" · "}
                {t("transfer.receivedAmount")} <Ltr>{formatAmount(dispute.receivedAmount)}</Ltr>
              </>
            ) : null}
            {dispute.note ? (
              <>
                {" · "}
                <bdi>{dispute.note}</bdi>
              </>
            ) : null}
          </Text>
        ) : null}
      </Stack>
    </Paper>
  );
};
