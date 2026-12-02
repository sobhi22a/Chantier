import { Button, Group, Modal, Stack, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";

import type { CashBoxResponse, CashTransferResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, Ltr, useLanguage } from "@chantier-frontend/i18n";

import { siteLabel } from "../types/cashTypes";

export interface ReceiptDialogProps {
  transfer: CashTransferResponse;
  box: CashBoxResponse;
  loading: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}

/**
 * « J'ai reçu » (CA-CAI-002.2) : le titulaire relit le montant et le NOM DU CHANTIER en grand avant de confirmer, avec « Remis par
 * [nom] le JJ/MM/AAAA ». Deux gestes : le bouton de la caisse, puis celui-ci. Confirmer est définitif (une erreur se corrige par une
 * restitution ou une nouvelle alimentation).
 */
export const ReceiptDialog = ({ transfer, box, loading, onConfirm, onCancel }: ReceiptDialogProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { language } = useLanguage();

  return (
    <Modal opened onClose={onCancel} centered title={t("cash:receipt.title")} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      <Stack gap="md">
        <Text fz={28} fw={800}>
          <Ltr>{formatAmount(transfer.amount)}</Ltr>
        </Text>
        <Text fz="xl" fw={700}>
          <bdi>{siteLabel(box, language)}</bdi>
        </Text>
        <Text>{t("cash:transfer.handedBy", { name: transfer.createdByName ?? "—", date: formatDateOnly(transfer.date) ?? "" })}</Text>
        <Text size="sm" c="dimmed">
          {t("cash:receipt.final")}
        </Text>
        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={loading}>
            {t("common:actions.cancel")}
          </Button>
          <Button color="green" onClick={onConfirm} loading={loading}>
            {t("cash:receipt.confirm")}
          </Button>
        </Group>
      </Stack>
    </Modal>
  );
};
