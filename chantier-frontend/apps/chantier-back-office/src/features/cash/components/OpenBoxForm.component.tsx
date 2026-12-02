import { zodResolver } from "@hookform/resolvers/zod";
import { Button, Group, Select, Stack, TextInput } from "@mantine/core";
import { useState } from "react";
import { Controller, FormProvider, useForm, useWatch } from "react-hook-form";
import { useTranslation } from "react-i18next";

import type { CashEligibleHolder } from "@chantier-frontend/api-core";
import { useLanguage } from "@chantier-frontend/i18n";
import { applyServerErrors, useFieldError, type CodeToField } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { emptyOpenBoxFormValues, openBoxFormSchema, type OpenBoxFormValues } from "../types/cashForms.zod";
import { siteLabel } from "../types/cashTypes";
import { TransferFields } from "./TransferFields.component";

export interface OpenBoxFormProps {
  /** Chefs actifs et leurs chantiers affectés non archivés sans caisse ouverte (`GET /cash-boxes/eligible-holders`). */
  holders: readonly CashEligibleHolder[];
  onSubmit: (values: OpenBoxFormValues) => Promise<unknown>;
  onCancel: () => void;
}

const CODE_TO_FIELD: CodeToField<OpenBoxFormValues> = {
  CHEF_NON_AFFECTE: "siteId",
  CAISSE_DEJA_OUVERTE: "siteId",
  CHANTIER_ARCHIVE: "siteId",
  DATE_INVALIDE: "date",
};

/**
 * Ouvrir une caisse (CA-CAI-001.1) : un chef, un chantier, un premier montant (première alimentation, à confirmer par le chef) et
 * un seuil « solde bas » facultatif. Seuls les couples sans caisse ouverte sont proposés ; un chef qui n'a qu'un chantier le voit
 * préchoisi (CA-CAI-001.8).
 */
export const OpenBoxForm = ({ holders, onSubmit, onCancel }: OpenBoxFormProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { language } = useLanguage();
  const fieldError = useFieldError();
  const [submitError, setSubmitError] = useState<unknown>(null);
  const form = useForm<OpenBoxFormValues>({ resolver: zodResolver(openBoxFormSchema), defaultValues: emptyOpenBoxFormValues() });
  const {
    control,
    handleSubmit,
    setError,
    setValue,
    formState: { errors, isSubmitting },
  } = form;
  const holderUserId = useWatch({ control, name: "holderUserId" });
  const holder = holders.find((candidate) => candidate.userId === holderUserId);

  const submit = async (values: OpenBoxFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(values);
    if (error && !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  return (
    <FormProvider {...form}>
      <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts error={submitError} generalTitle={t("cash:open.generalError")} />
          <Controller
            control={control}
            name="holderUserId"
            render={({ field }) => (
              <Select
                label={t("cash:open.holder")}
                placeholder={t("cash:open.holderPlaceholder")}
                required
                searchable
                allowDeselect={false}
                nothingFoundMessage={t("cash:open.noHolder")}
                data={holders.map((candidate) => ({ value: candidate.userId, label: candidate.fullName }))}
                error={fieldError(errors.holderUserId)}
                value={field.value === "" ? null : field.value}
                onChange={(value) => {
                  field.onChange(value ?? "");
                  // Un seul chantier possible : choisi d'office ; sinon l'ancien choix ne vaut plus pour ce chef.
                  const chosen = holders.find((candidate) => candidate.userId === value);
                  setValue("siteId", chosen?.sites.length === 1 ? (chosen.sites[0]?.siteId ?? "") : "");
                }}
              />
            )}
          />
          <Controller
            control={control}
            name="siteId"
            render={({ field }) => (
              <Select
                label={t("cash:open.site")}
                description={t("cash:open.siteHelp")}
                placeholder={t("cash:open.sitePlaceholder")}
                required
                searchable
                allowDeselect={false}
                disabled={!holder}
                data={(holder?.sites ?? []).map((site) => ({
                  value: site.siteId,
                  label: siteLabel({ siteCode: site.code, siteName: site.name, siteNameAr: site.nameAr }, language),
                }))}
                error={fieldError(errors.siteId)}
                value={field.value === "" ? null : field.value}
                onChange={(value) => field.onChange(value ?? "")}
              />
            )}
          />
          <TransferFields autoFocusAmount={false} />
          <Controller
            control={control}
            name="threshold"
            render={({ field }) => (
              <TextInput
                label={t("cash:open.threshold")}
                description={t("cash:open.thresholdHelp")}
                inputMode="decimal"
                dir="ltr"
                error={fieldError(errors.threshold)}
                value={field.value}
                onChange={(event) => field.onChange(event.currentTarget.value)}
              />
            )}
          />
          <Group justify="flex-end">
            <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSubmitting}>
              {t("cash:open.submit")}
            </Button>
          </Group>
        </Stack>
      </form>
    </FormProvider>
  );
};
