import { Button, Group, Modal, Select, Stack, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useUnitRatesCreateMutation, useUnitRatesUpdateMutation, type MeasureUnit, type UnitRateResponse } from "@chantier-frontend/api-core";
import { useQuantityFormatter } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { amountText, parseAmount } from "../types/payrollForm";

export interface UnitRateFormModalContainerProps {
  /** Prix à modifier ; absent pour une création. */
  rate?: UnitRateResponse;
  /** Unités sans prix, proposées à la création. */
  freeUnits: readonly MeasureUnit[];
  onClose: () => void;
}

/** Prix par défaut d'une unité : création et modification (avec `version`). */
export const UnitRateFormModalContainer = ({ rate, freeUnits, onClose }: UnitRateFormModalContainerProps) => {
  const { t } = useTranslation(["team", "common", "errors"]);
  const { unitName } = useQuantityFormatter();
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState(rate);
  const [unit, setUnit] = useState<MeasureUnit | null>(rate?.unit ?? null);
  const [price, setPrice] = useState(amountText(rate?.unitPrice));
  const [errors, setErrors] = useState<{ unit?: string; price?: string }>({});
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [create, createState] = useUnitRatesCreateMutation();
  const [update, updateState] = useUnitRatesUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    const unitPrice = parseAmount(price);
    if (!unit || !unitPrice) {
      setErrors({
        unit: unit ? undefined : t("team:unitRates.unitRequired"),
        price: unitPrice ? undefined : t("team:unitRates.priceRequired"),
      });
      return;
    }
    setSubmitError(null);
    try {
      if (edited) await update({ unitRateId: edited.id, updateUnitRateRequest: { version: edited.version, unitPrice } }).unwrap();
      else await create({ createUnitRateRequest: { unit, unitPrice } }).unwrap();
      showNotification({ type: "success", message: t(edited ? "team:unitRates.updated" : "team:unitRates.created") });
      onClose();
    } catch (error) {
      if (isApiError(error) && error.code === "PRIX_UNITE_EXISTANT") setErrors({ unit: t("errors:PRIX_UNITE_EXISTANT") });
      else setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t(edited ? "team:unitRates.editTitle" : "team:unitRates.createTitle")}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<UnitRateResponse>
            error={submitError}
            generalTitle={t("team:unitRates.generalError")}
            conflict={{
              title: t("team:payroll.conflictTitle"),
              message: () => t("team:payroll.conflictMessage"),
              reloadLabel: t("common:actions.reload"),
              onReload: (current) => {
                setEdited(current);
                setPrice(amountText(current.unitPrice));
                setSubmitError(null);
              },
            }}
          />
          <Select
            label={t("team:unitRates.unit")}
            required
            disabled={edited !== undefined}
            allowDeselect={false}
            data={(edited ? [edited.unit] : freeUnits).map((value) => ({ value, label: unitName(value) }))}
            value={unit}
            error={errors.unit}
            onChange={(value) => {
              setUnit(value as MeasureUnit);
              setErrors({});
            }}
          />
          <TextInput
            label={t("team:unitRates.price")}
            required
            inputMode="decimal"
            dir="ltr"
            value={price}
            error={errors.price}
            onChange={(event) => {
              setPrice(event.currentTarget.value);
              setErrors({});
            }}
          />
          <Group justify="flex-end">
            <Button variant="default" onClick={onClose} disabled={isSaving}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSaving}>
              {edited ? t("common:actions.save") : t("common:actions.create")}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
