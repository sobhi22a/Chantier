import { zodResolver } from "@hookform/resolvers/zod";
import { Alert, Button, Group, Stack, Text } from "@mantine/core";
import { IconAlertTriangle } from "@tabler/icons-react";
import { useState } from "react";
import { FormProvider, useForm, useWatch } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { useCashBoxesLedgerQuery } from "@chantier-frontend/api-core";
import { formatDateOnly, todayDateOnly } from "@chantier-frontend/i18n";
import { applyServerErrors, type CodeToField } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { emptyFundingFormValues, fundingFormSchema, type FundingFormValues } from "../types/cashForms.zod";
import { parseDinars } from "../types/cashTypes";
import { TransferFields } from "./TransferFields.component";

export interface FundingFormProps {
  boxId: string;
  /** « Karim Z. · CH-ECO-UV18 » : à qui l'argent est remis, en grand (la direction se trompe vite de caisse sinon). */
  target: string;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'enregistrement a réussi. */
  onSubmit: (values: FundingFormValues) => Promise<unknown>;
  onCancel: () => void;
}

const CODE_TO_FIELD: CodeToField<FundingFormValues> = { DATE_INVALIDE: "date" };

/**
 * Alimenter une caisse (CA-CAI-002.1) : montant en dinars, date de remise, mode, référence, remarque. Le solde ne change pas : le
 * titulaire confirme d'abord. Avertissement non bloquant « Même montant déjà remis » (CA-CAI-002.7).
 */
export const FundingForm = ({ boxId, target, onSubmit, onCancel }: FundingFormProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const form = useForm<FundingFormValues>({ resolver: zodResolver(fundingFormSchema), defaultValues: emptyFundingFormValues() });
  const {
    handleSubmit,
    setError,
    control,
    formState: { isSubmitting },
  } = form;
  const values = useWatch({ control });

  // Doublon probable : une alimentation non annulée de même montant à la même date, sur cette caisse (le serveur marque aussi la ligne).
  const amount = parseDinars(values.amount ?? "");
  const date = values.date ?? null;
  const ready = amount !== null && date !== null;
  const sameDay = useCashBoxesLedgerQuery({ boxId, kind: "Funding", from: date, to: date, pageSize: 200 }, { skip: !ready });
  const duplicate = ready && (sameDay.data?.items ?? []).some((line) => line.amount === amount && line.status !== "Cancelled");

  const submit = async (formValues: FundingFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(formValues);
    if (error && !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  return (
    <FormProvider {...form}>
      <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts error={submitError} generalTitle={t("cash:funding.generalError")} />
          <Text fz="lg" fw={700}>
            <bdi>{target}</bdi>
          </Text>
          <TransferFields />
          {duplicate ? (
            <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="status">
              {date === todayDateOnly() ? t("cash:funding.duplicateToday") : t("cash:funding.duplicateOnDate", { date: formatDateOnly(date) ?? "" })}
            </Alert>
          ) : null}
          <Group justify="flex-end">
            <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSubmitting}>
              {t("cash:funding.submit")}
            </Button>
          </Group>
        </Stack>
      </form>
    </FormProvider>
  );
};
