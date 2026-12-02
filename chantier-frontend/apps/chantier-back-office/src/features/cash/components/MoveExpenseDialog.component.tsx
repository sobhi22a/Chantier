import { Alert, Button, Group, Modal, Select, Stack, Text } from "@mantine/core";
import { IconInfoCircle } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

export interface MoveTarget {
  id: string;
  /** « CH-LOG-OL40 · CAI-002 » : le chantier d'abord, le chef se trompe de caisse par le chantier. */
  label: string;
}

export interface MoveExpenseDialogProps {
  number: string;
  /** Les autres caisses ouvertes du même titulaire. */
  targets: readonly MoveTarget[];
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si la dépense a été mise sur l'autre caisse. */
  onSubmit: (targetId: string) => Promise<unknown>;
  onCancel: () => void;
}

/**
 * « Mettre sur une autre caisse » (erreur de caisse, CA-CAI-006.7) : l'originale est annulée (« mauvaise caisse »), une nouvelle
 * dépense naît sur la caisse choisie avec ses photos et un nouveau numéro. Rien n'est perdu.
 */
export const MoveExpenseDialog = ({ number, targets, onSubmit, onCancel }: MoveExpenseDialogProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const [target, setTarget] = useState<string | null>(targets[0]?.id ?? null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<unknown>(null);

  const submit = async () => {
    if (!target) return;
    setBusy(true);
    setError(null);
    const failure = await onSubmit(target);
    setBusy(false);
    if (failure) setError(failure);
  };

  return (
    <Modal opened onClose={onCancel} title={t("cash:move.title", { number })} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      <Stack gap="md">
        <Text>{t("cash:move.intro")}</Text>
        <FormSubmitAlerts error={error} generalTitle={t("common:state.error")} />
        {targets.length === 0 ? (
          <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
            {t("cash:move.none")}
          </Alert>
        ) : (
          <Select
            label={t("cash:move.target")}
            required
            allowDeselect={false}
            data={targets.map((option) => ({ value: option.id, label: option.label }))}
            value={target}
            onChange={setTarget}
          />
        )}
        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={busy}>
            {t("common:actions.cancel")}
          </Button>
          <Button onClick={() => void submit()} loading={busy} disabled={target === null}>
            {t("cash:move.confirm")}
          </Button>
        </Group>
      </Stack>
    </Modal>
  );
};
