import { Button, Group, Modal, Stack, Text, Textarea } from "@mantine/core";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { NOTE_MAX } from "../types/cashTypes";

export interface ReplyDialogProps {
  title: string;
  /** Ce que la direction a demandé : le chef y répond avant de renvoyer la dépense. */
  request: string | null;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si la dépense est renvoyée. */
  onSubmit: (reply: string | null) => Promise<unknown>;
  onCancel: () => void;
}

/** « Renvoyer » une dépense à compléter : une réponse facultative, puis la dépense repasse à contrôler (CA-CAI-009.6). */
export const ReplyDialog = ({ title, request, onSubmit, onCancel }: ReplyDialogProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const [reply, setReply] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<unknown>(null);

  const submit = async () => {
    setBusy(true);
    setError(null);
    const failure = await onSubmit(reply.trim() === "" ? null : reply.trim());
    setBusy(false);
    if (failure) setError(failure);
  };

  return (
    <Modal opened onClose={onCancel} title={title} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      <Stack gap="md">
        {request ? (
          <Text>
            {t("cash:reply.requested")} <bdi>{request}</bdi>
          </Text>
        ) : null}
        <FormSubmitAlerts error={error} generalTitle={t("common:state.error")} />
        <Textarea
          label={t("cash:reply.label")}
          description={t("cash:reason.noteHelp", { count: NOTE_MAX })}
          maxLength={NOTE_MAX}
          autosize
          minRows={2}
          data-autofocus
          value={reply}
          onChange={(event) => setReply(event.currentTarget.value)}
        />
        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={busy}>
            {t("common:actions.cancel")}
          </Button>
          <Button onClick={() => void submit()} loading={busy}>
            {t("cash:reply.confirm")}
          </Button>
        </Group>
      </Stack>
    </Modal>
  );
};
