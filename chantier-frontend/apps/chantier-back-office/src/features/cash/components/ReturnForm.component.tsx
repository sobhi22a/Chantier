import { zodResolver } from "@hookform/resolvers/zod";
import { Alert, Button, Group, Stack, Text } from "@mantine/core";
import { IconInfoCircle } from "@tabler/icons-react";
import { useState } from "react";
import { FormProvider, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { formatAmount, Ltr } from "@chantier-frontend/i18n";
import { applyServerErrors, type CodeToField } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { dinarsText } from "../types/cashTypes";
import { emptyFundingFormValues, fundingFormSchema, type FundingFormValues } from "../types/cashForms.zod";
import { TransferFields } from "./TransferFields.component";

export interface ReturnFormProps {
  /** « Karim Z. · CH-ECO-UV18 » : de quelle caisse l'argent sort, en grand. */
  target: string;
  /** Disponible de la caisse : le plus que l'on puisse rendre (le serveur reste juge, `MONTANT_SUPERIEUR_AU_DISPONIBLE`). */
  available: number;
  /** Direction qui constate une restitution : la remarque dit pourquoi le chef n'a pas pu la saisir lui-même (obligatoire). */
  observed?: boolean;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'enregistrement a réussi. */
  onSubmit: (values: FundingFormValues) => Promise<unknown>;
  onCancel: () => void;
}

const CODE_TO_FIELD: CodeToField<FundingFormValues> = { DATE_INVALIDE: "date", MONTANT_SUPERIEUR_AU_DISPONIBLE: "amount" };

/**
 * Rendre de l'argent à la direction (CA-CAI-010.1) : montant, date, mode, référence, remarque. « Tout rendre » reprend le disponible de
 * la caisse. Le solde ne change qu'à la confirmation de la direction ; le disponible baisse tout de suite.
 */
export const ReturnForm = ({ target, available, observed = false, onSubmit, onCancel }: ReturnFormProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const form = useForm<FundingFormValues>({ resolver: zodResolver(fundingFormSchema), defaultValues: emptyFundingFormValues() });
  const {
    handleSubmit,
    setError,
    setValue,
    formState: { isSubmitting },
  } = form;

  const submit = async (values: FundingFormValues) => {
    setSubmitError(null);
    if (observed && values.note.trim() === "") {
      setError("note", { type: "custom", message: "cash:form.noteRequired" });
      return;
    }

    const error = await onSubmit(values);
    if (error && !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  return (
    <FormProvider {...form}>
      <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts error={submitError} generalTitle={t("cash:return.generalError")} />
          <Text fz="lg" fw={700}>
            <bdi>{target}</bdi>
          </Text>
          <Alert color="blue" variant="light" icon={<IconInfoCircle aria-hidden />}>
            {t("cash:return.available")} <Ltr>{formatAmount(available)}</Ltr>
          </Alert>
          <Button
            variant="light"
            disabled={available <= 0}
            onClick={() => setValue("amount", dinarsText(available), { shouldDirty: true, shouldValidate: true })}
          >
            {t("cash:return.all")}
          </Button>
          <TransferFields />
          {observed ? <Text size="sm">{t("cash:return.observedHelp")}</Text> : null}
          <Group justify="flex-end">
            <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSubmitting}>
              {observed ? t("cash:return.submitObserved") : t("cash:return.submit")}
            </Button>
          </Group>
        </Stack>
      </form>
    </FormProvider>
  );
};
