import { Alert, Button, Group, List, Modal, Stack, Text } from "@mantine/core";
import { IconAlertTriangle } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";

import type { CashBoxResponse, CashClosureBlockers } from "@chantier-frontend/api-core";
import { formatAmount, Ltr } from "@chantier-frontend/i18n";

export interface CloseBoxDialogProps {
  box: Pick<CashBoxResponse, "number" | "siteCode" | "holderName">;
  /** Ce qui empêche de clôturer (fiche de la caisse) ; `null` : rien n'est connu, le serveur jugera. */
  blockers: CashClosureBlockers | null;
  loading: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}

/** Une caisse se clôture quand son solde est nul et que plus rien n'est à confirmer ni à contrôler (CA-CAI-013.1) : sinon on dit quoi régler. */
export const CloseBoxDialog = ({ box, blockers, loading, onConfirm, onCancel }: CloseBoxDialogProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const hasBalance = blockers !== null && blockers.balance !== 0;
  const pending = blockers?.pendingTransfers ?? [];
  const toControl = blockers?.expensesToControl ?? [];
  const blocked = hasBalance || pending.length > 0 || toControl.length > 0;

  return (
    <Modal opened onClose={onCancel} title={t("cash:close.title", { box: `${box.siteCode} / ${box.number}` })} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      <Stack gap="md">
        <Text>{t("cash:close.intro", { name: box.holderName })}</Text>
        {blocked ? (
          <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} title={t("cash:close.blockedTitle")} role="alert">
            <List size="sm" spacing={4}>
              {hasBalance ? (
                <List.Item>
                  {t("cash:close.balance")} <Ltr>{formatAmount(blockers.balance)}</Ltr>
                </List.Item>
              ) : null}
              {pending.length > 0 ? (
                <List.Item>
                  {t("cash:close.pending")} <Ltr>{pending.join(", ")}</Ltr>
                </List.Item>
              ) : null}
              {toControl.length > 0 ? (
                <List.Item>
                  {t("cash:close.toControl")} <Ltr>{toControl.join(", ")}</Ltr>
                </List.Item>
              ) : null}
            </List>
          </Alert>
        ) : (
          <Text>{t("cash:close.ready")}</Text>
        )}
        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={loading}>
            {t("common:actions.cancel")}
          </Button>
          <Button color="red" onClick={onConfirm} loading={loading} disabled={blocked}>
            {t("cash:close.confirm")}
          </Button>
        </Group>
      </Stack>
    </Modal>
  );
};
