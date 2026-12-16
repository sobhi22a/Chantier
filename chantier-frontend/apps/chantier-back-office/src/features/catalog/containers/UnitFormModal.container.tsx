import { Button, Group, Modal, Stack, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useUnitsUpdateMutation, type UnitResponse } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

export interface UnitFormModalContainerProps {
  unit: UnitResponse;
  onClose: () => void;
}

const valuesOf = (unit: UnitResponse) => ({
  nameFr: unit.nameFr,
  nameAr: unit.nameAr ?? "",
  symbolFr: unit.symbolFr,
  symbolAr: unit.symbolAr ?? "",
});

/** Renommage d'une unité (avec `version`) : noms et symboles seulement, le code ne change jamais. */
export const UnitFormModalContainer = ({ unit, onClose }: UnitFormModalContainerProps) => {
  const { t } = useTranslation(["catalog", "common", "errors"]);
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState<UnitResponse>(unit);
  const [values, setValues] = useState(valuesOf(unit));
  const [errors, setErrors] = useState<{ nameFr?: string; symbolFr?: string }>({});
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [update, { isLoading }] = useUnitsUpdateMutation();

  const field = (key: keyof typeof values) => ({
    value: values[key],
    onChange: (event: { currentTarget: { value: string } }) => {
      const { value } = event.currentTarget;
      setValues((current) => ({ ...current, [key]: value }));
      setErrors((current) => ({ ...current, [key]: undefined }));
    },
  });

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isLoading) return;
    const nameFr = values.nameFr.trim();
    const symbolFr = values.symbolFr.trim();
    if (!nameFr || !symbolFr) {
      setErrors({
        nameFr: nameFr ? undefined : t("catalog:units.nameRequired"),
        symbolFr: symbolFr ? undefined : t("catalog:units.symbolRequired"),
      });
      return;
    }
    setSubmitError(null);
    try {
      await update({
        unitId: edited.id,
        updateUnitRequest: {
          version: edited.version,
          nameFr,
          symbolFr,
          nameAr: values.nameAr.trim() || null,
          symbolAr: values.symbolAr.trim() || null,
        },
      }).unwrap();
      showNotification({ type: "success", message: t("catalog:units.updated") });
      onClose();
    } catch (error) {
      if (isApiError(error) && error.code === "UNITE_EXISTANTE") setErrors({ nameFr: t("errors:UNITE_EXISTANTE") });
      else setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t("catalog:units.editTitle", { code: edited.code })}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<UnitResponse>
            error={submitError}
            generalTitle={t("catalog:units.generalError")}
            conflict={{
              title: t("catalog:units.conflictTitle"),
              message: () => t("catalog:units.conflictMessage"),
              reloadLabel: t("common:actions.reload"),
              onReload: (current) => {
                setEdited(current);
                setValues(valuesOf(current));
                setSubmitError(null);
              },
            }}
          />
          <TextInput label={t("catalog:units.fields.nameFr")} required maxLength={50} error={errors.nameFr} {...field("nameFr")} />
          <TextInput label={t("catalog:units.fields.symbolFr")} required maxLength={12} error={errors.symbolFr} {...field("symbolFr")} />
          <TextInput label={t("catalog:units.fields.nameAr")} dir="rtl" maxLength={50} {...field("nameAr")} />
          <TextInput label={t("catalog:units.fields.symbolAr")} dir="rtl" maxLength={12} {...field("symbolAr")} />
          <Group justify="flex-end">
            <Button variant="default" onClick={onClose} disabled={isLoading}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isLoading}>
              {t("common:actions.save")}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
