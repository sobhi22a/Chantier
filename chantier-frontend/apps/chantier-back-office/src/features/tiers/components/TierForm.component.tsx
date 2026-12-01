import { zodResolver } from "@hookform/resolvers/zod";
import { Autocomplete, Button, Fieldset, Group, MultiSelect, Select, Stack, Textarea, TextInput } from "@mantine/core";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { isApiError, type TierResponse } from "@chantier-frontend/api-core";
import { applyServerErrors, useFieldError, type CodeToField } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { tierFormSchema, tierToFormValues, type TierFormValues } from "../types/tierForm.zod";

export interface TierFormProps {
  mode: "create" | "edit";
  initialValues: TierFormValues;
  trades: ReadonlyArray<{ value: string; label: string }>;
  wilayas: ReadonlyArray<{ value: string; label: string }>;
  /** Communes de la wilaya choisie (suggestions : la saisie libre reste possible). */
  communes: readonly string[];
  /** Le conteneur charge les communes de la wilaya choisie. */
  onWilayaChange: (wilaya: string) => void;
  /** Le téléphone n'existe dans le formulaire que pour un rôle qui le voit (`TierPhone.View`). */
  canEditPhone: boolean;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'enregistrement a réussi. */
  onSubmit: (values: TierFormValues) => Promise<unknown>;
  onCancel: () => void;
  onConflictReload?: (current: TierResponse) => void;
}

const CODE_TO_FIELD: CodeToField<TierFormValues> = { METIER_INACTIF: "tradeIds" };

/** Formulaire d'une personne : un ou plusieurs métiers. */
export const TierForm = ({ mode, initialValues, trades, wilayas, communes, onWilayaChange, canEditPhone, onSubmit, onCancel, onConflictReload }: TierFormProps) => {
  const { t } = useTranslation(["team", "common"]);
  const fieldError = useFieldError();
  const [submitError, setSubmitError] = useState<unknown>(null);

  const {
    register,
    control,
    handleSubmit,
    setError,
    reset,
    setValue,
    formState: { errors, isSubmitting },
  } = useForm<TierFormValues>({ resolver: zodResolver(tierFormSchema), defaultValues: initialValues });

  const submit = async (values: TierFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(values);
    if (!error) return;
    const isConflict = isApiError(error) && error.code === "CONFLIT_VERSION";
    if (isConflict || !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  return (
    <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
      <Stack gap="md">
        <FormSubmitAlerts<TierResponse>
          error={submitError}
          generalTitle={t("team:tiers.generalError")}
          conflict={{
            title: t("team:tiers.conflictTitle"),
            message: (current) => t("team:tiers.conflictMessage", { name: current.updatedByName ?? "—" }),
            reloadLabel: t("common:actions.reload"),
            onReload: (current) => {
              reset(tierToFormValues(current));
              onWilayaChange(current.wilaya ?? "");
              onConflictReload?.(current);
              setSubmitError(null);
            },
          }}
        />

        <TextInput label={t("team:tiers.fields.fullName")} required error={fieldError(errors.fullName)} {...register("fullName")} />
        <Controller
          control={control}
          name="tradeIds"
          render={({ field }) => (
            <MultiSelect
              label={t("team:tiers.fields.trades")}
              placeholder={t("team:tiers.fields.tradesPlaceholder")}
              nothingFoundMessage={t("team:tiers.fields.tradesNothing")}
              required
              searchable
              data={[...trades]}
              value={field.value}
              onChange={field.onChange}
              error={fieldError(errors.tradeIds as { message?: string } | undefined)}
            />
          )}
        />
        {canEditPhone ? (
          <TextInput
            label={t("team:tiers.fields.phone")}
            description={t("team:tiers.fields.phoneHelp")}
            inputMode="tel"
            dir="ltr"
            error={fieldError(errors.phone)}
            {...register("phone")}
          />
        ) : null}
        <Fieldset legend={t("team:tiers.fields.addressSection")}>
          <Stack gap="md">
            <Controller
              control={control}
              name="wilaya"
              render={({ field }) => (
                <Select
                  label={t("team:tiers.fields.wilaya")}
                  placeholder={t("team:tiers.fields.wilayaPlaceholder")}
                  searchable
                  clearable
                  data={[...wilayas]}
                  value={field.value === "" ? null : field.value}
                  onChange={(value) => {
                    field.onChange(value ?? "");
                    setValue("commune", "");
                    onWilayaChange(value ?? "");
                  }}
                />
              )}
            />
            <Controller
              control={control}
              name="commune"
              render={({ field }) => (
                <Autocomplete
                  label={t("team:tiers.fields.commune")}
                  placeholder={t("team:tiers.fields.communePlaceholder")}
                  data={[...communes]}
                  value={field.value}
                  onChange={field.onChange}
                  error={fieldError(errors.commune)}
                />
              )}
            />
            <TextInput label={t("team:tiers.fields.address")} error={fieldError(errors.address)} {...register("address")} />
          </Stack>
        </Fieldset>
        <Textarea label={t("team:tiers.fields.note")} autosize minRows={2} error={fieldError(errors.note)} {...register("note")} />

        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
            {t("common:actions.cancel")}
          </Button>
          <Button type="submit" loading={isSubmitting}>
            {mode === "create" ? t("common:actions.create") : t("common:actions.save")}
          </Button>
        </Group>
      </Stack>
    </form>
  );
};
