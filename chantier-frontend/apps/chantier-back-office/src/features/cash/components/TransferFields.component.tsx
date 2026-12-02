import { SegmentedControl, Stack, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { Controller, useFormContext } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { todayDateOnly } from "@chantier-frontend/i18n";
import { useFieldError } from "@chantier-frontend/user-interface";

import type { FundingFormValues } from "../types/cashForms.zod";
import { NOTE_MAX, PAYMENT_MODES, REFERENCE_MAX } from "../types/cashTypes";
import { AmountField } from "./AmountField.component";

/**
 * Les champs d'une remise d'argent (ouverture et alimentation) : montant, date de remise, mode, référence, remarque. Lus dans le
 * `FormProvider` du formulaire qui les contient (le formulaire d'ouverture ajoute le titulaire, le chantier et le seuil).
 */
export const TransferFields = ({ autoFocusAmount = true }: { autoFocusAmount?: boolean }) => {
  const { t } = useTranslation("cash");
  const fieldError = useFieldError();
  const {
    control,
    register,
    formState: { errors },
  } = useFormContext<FundingFormValues>();

  return (
    <Stack gap="md">
      <Controller
        control={control}
        name="amount"
        render={({ field }) => (
          <AmountField label={t("form.amount")} value={field.value} onChange={field.onChange} error={fieldError(errors.amount)} autoFocus={autoFocusAmount} />
        )}
      />
      <Controller
        control={control}
        name="date"
        render={({ field }) => (
          <DatePickerInput
            label={t("form.fundingDate")}
            description={t("form.fundingDateHelp")}
            required
            maxDate={todayDateOnly()}
            valueFormat="DD/MM/YYYY"
            error={fieldError(errors.date)}
            value={field.value}
            onChange={field.onChange}
          />
        )}
      />
      <Controller
        control={control}
        name="paymentMode"
        render={({ field }) => (
          <SegmentedControl
            fullWidth
            aria-label={t("form.paymentMode")}
            value={field.value}
            onChange={field.onChange}
            data={PAYMENT_MODES.map((mode) => ({ value: mode, label: t(`paymentMode.${mode}`) }))}
          />
        )}
      />
      <TextInput
        label={t("form.reference")}
        description={t("form.referenceHelp")}
        maxLength={REFERENCE_MAX}
        dir="ltr"
        error={fieldError(errors.reference)}
        {...register("reference")}
      />
      <TextInput label={t("form.fundingNote")} maxLength={NOTE_MAX} error={fieldError(errors.note)} {...register("note")} />
    </Stack>
  );
};
