import { zodResolver } from "@hookform/resolvers/zod";
import { Button, Group, Stack, TextInput } from "@mantine/core";
import { useState } from "react";
import { useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";

import type { CashBoxResponse } from "@chantier-frontend/api-core";
import { applyServerErrors, useFieldError } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { thresholdFormSchema, thresholdToFormValues, type ThresholdFormValues } from "../types/cashForms.zod";

export interface ThresholdFormProps {
  box: CashBoxResponse;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'enregistrement a réussi. */
  onSubmit: (values: ThresholdFormValues) => Promise<unknown>;
  onCancel: () => void;
  onConflictReload?: (current: CashBoxResponse) => void;
}

/** Seuil « solde bas » d'une caisse (CA-CAI-008.5) : vide, aucun seuil (aucun montant inventé). */
export const ThresholdForm = ({ box, onSubmit, onCancel, onConflictReload }: ThresholdFormProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const fieldError = useFieldError();
  const [submitError, setSubmitError] = useState<unknown>(null);
  const {
    register,
    handleSubmit,
    setError,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<ThresholdFormValues>({ resolver: zodResolver(thresholdFormSchema), defaultValues: thresholdToFormValues(box) });

  const submit = async (values: ThresholdFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(values);
    if (error && !applyServerErrors(error, setError)) setSubmitError(error);
  };

  return (
    <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
      <Stack gap="md">
        <FormSubmitAlerts<CashBoxResponse>
          error={submitError}
          generalTitle={t("cash:threshold.generalError")}
          conflict={{
            title: t("cash:threshold.conflictTitle"),
            message: () => t("cash:threshold.conflictMessage"),
            reloadLabel: t("common:actions.reload"),
            onReload: (current) => {
              reset(thresholdToFormValues(current));
              onConflictReload?.(current);
              setSubmitError(null);
            },
          }}
        />
        <TextInput
          label={t("cash:threshold.label")}
          description={t("cash:threshold.help")}
          inputMode="decimal"
          dir="ltr"
          data-autofocus
          error={fieldError(errors.threshold)}
          {...register("threshold")}
        />
        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
            {t("common:actions.cancel")}
          </Button>
          <Button type="submit" loading={isSubmitting}>
            {t("common:actions.save")}
          </Button>
        </Group>
      </Stack>
    </form>
  );
};
