import { zodResolver } from "@hookform/resolvers/zod";
import { Button, Group, Modal, Select, Stack, Text, Textarea } from "@mantine/core";
import { useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { applyServerErrors, useFieldError } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { useReasonLabel, type ReasonList } from "../containers/useReasonLabel";
import { emptyReasonFormValues, reasonFormSchema, type ReasonFormValues } from "../types/cashForms.zod";
import { NOTE_MAX, OTHER_REASON } from "../types/cashTypes";
import { AmountField } from "./AmountField.component";

export interface ReasonDialogProps {
  title: string;
  intro: string;
  confirmLabel: string;
  /** Liste de motifs du cas, telle que publiée par le serveur (`GET /settings/cash`, ensemble ouvert). */
  list: ReasonList;
  reasons: readonly string[];
  /** Contestation d'une alimentation : « Montant différent » exige le montant réellement reçu. */
  withReceivedAmount?: boolean;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'action a réussi. */
  onSubmit: (values: ReasonFormValues) => Promise<unknown>;
  onCancel: () => void;
}

/** Motif obligatoire (contester une alimentation, annuler une dépense) : liste du serveur, remarque obligatoire pour « Autre ». */
export const ReasonDialog = ({ title, intro, confirmLabel, list, reasons, withReceivedAmount = false, onSubmit, onCancel }: ReasonDialogProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const fieldError = useFieldError();
  const reasonLabel = useReasonLabel();
  const [submitError, setSubmitError] = useState<unknown>(null);
  const {
    register,
    control,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<ReasonFormValues>({ resolver: zodResolver(reasonFormSchema), defaultValues: emptyReasonFormValues(withReceivedAmount) });
  const code = useWatch({ control, name: "reasonCode" });

  const submit = async (values: ReasonFormValues) => {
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
          <Controller
            control={control}
            name="reasonCode"
            render={({ field }) => (
              <Select
                label={t("cash:reason.label")}
                placeholder={t("cash:reason.placeholder")}
                required
                allowDeselect={false}
                data={reasons.map((reason) => ({ value: reason, label: reasonLabel(list, reason) }))}
                error={fieldError(errors.reasonCode)}
                value={field.value === "" ? null : field.value}
                onChange={(value) => field.onChange(value ?? "")}
              />
            )}
          />
          {withReceivedAmount && code === "WrongAmount" ? (
            <Controller
              control={control}
              name="receivedAmount"
              render={({ field }) => (
                <AmountField
                  label={t("cash:reason.receivedAmount")}
                  description={t("cash:reason.receivedAmountHelp")}
                  value={field.value}
                  onChange={field.onChange}
                  error={fieldError(errors.receivedAmount)}
                />
              )}
            />
          ) : null}
          <Textarea
            label={t("cash:reason.note")}
            description={t("cash:reason.noteHelp", { count: NOTE_MAX })}
            required={code === OTHER_REASON}
            maxLength={NOTE_MAX}
            autosize
            minRows={2}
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
