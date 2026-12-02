import { zodResolver } from "@hookform/resolvers/zod";
import { Button, Group, Modal, Stack, Text, Textarea } from "@mantine/core";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { applyServerErrors, useFieldError } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { noteOnlyFormSchema, type NoteOnlyFormValues } from "../types/cashForms.zod";
import { NOTE_MAX } from "../types/cashTypes";

export interface NoteDialogProps {
  title: string;
  intro: string;
  confirmLabel: string;
  noteLabel: string;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'action a réussi. */
  onSubmit: (values: NoteOnlyFormValues) => Promise<unknown>;
  onCancel: () => void;
}

/** Remarque libre obligatoire (annuler une alimentation : pas de liste de motifs, contrat §1). */
export const NoteDialog = ({ title, intro, confirmLabel, noteLabel, onSubmit, onCancel }: NoteDialogProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const fieldError = useFieldError();
  const [submitError, setSubmitError] = useState<unknown>(null);
  const {
    register,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<NoteOnlyFormValues>({ resolver: zodResolver(noteOnlyFormSchema), defaultValues: { reasonNote: "" } });

  const submit = async (values: NoteOnlyFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(values);
    if (error && !applyServerErrors(error, setError)) setSubmitError(error);
  };

  return (
    <Modal opened onClose={onCancel} title={title} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
        <Stack gap="md">
          <Text>{intro}</Text>
          <FormSubmitAlerts error={submitError} generalTitle={t("common:state.error")} />
          <Textarea
            label={noteLabel}
            description={t("cash:reason.noteHelp", { count: NOTE_MAX })}
            required
            maxLength={NOTE_MAX}
            autosize
            minRows={2}
            data-autofocus
            error={fieldError(errors.reasonNote)}
            {...register("reasonNote")}
          />
          <Group justify="flex-end">
            <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" color="red" loading={isSubmitting}>
              {confirmLabel}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
