import { zodResolver } from "@hookform/resolvers/zod";
import { Alert, Button, Group, SimpleGrid, Stack, Text, Textarea, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { IconAlertTriangle } from "@tabler/icons-react";
import { useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { isApiError } from "@chantier-frontend/api-core";
import { todayDateOnly } from "@chantier-frontend/i18n";
import { applyServerErrors, useFieldError, type CodeToField } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { orderFormSchema, orderToFormValues, ORDER_NOTE_MAX, parsePrice, type OrderFormValues } from "../types/orderForm.zod";
import { daysBetween } from "../types/quantityMirror";
import type { RequestDetail } from "../types/requestTypes";
import { OrderLines, OrderPriceField, OrderTotal } from "./OrderLines.component";
import { useProductDisplay } from "./RequestDetailView.component";
import { SupplierSelect } from "./SupplierSelect.component";

export interface OrderFormProps {
  request: RequestDetail;
  initialValues: OrderFormValues;
  /** Prix et référence externe : seulement si le serveur les fournit à cet utilisateur (`Prices.View`). */
  withCommercial: boolean;
  onSubmit: (values: OrderFormValues) => Promise<unknown>;
  onCancel: () => void;
  onConflictReload?: (current: RequestDetail) => void;
}

const CODE_TO_FIELD: CodeToField<OrderFormValues> = {
  DATE_INVALIDE: "orderDate",
  FOURNISSEUR_INACTIF: "supplierId",
};

/**
 * Modification d'une commande, dans la même présentation que sa création : fournisseur, dates, référence externe et prix de
 * cette commande (la fiche produit ne bouge pas). La quantité est celle de la demande ; le montant est recalculé par le
 * serveur à l'enregistrement.
 */
export const OrderForm = ({ request, initialValues, withCommercial, onSubmit, onCancel, onConflictReload }: OrderFormProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const productDisplay = useProductDisplay();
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
  } = useForm<OrderFormValues>({ resolver: zodResolver(orderFormSchema), defaultValues: initialValues });

  const values = useWatch({ control });
  // Avertissement indicatif (jamais bloquant) : le serveur renvoie `plannedAfterNeedDays` après l'enregistrement.
  const lateDays = values.expectedDeliveryDate ? daysBetween(request.neededBy, values.expectedDeliveryDate) : 0;
  const commercial = request.order?.commercial ?? null;
  const price = commercial?.unitPrice;
  const initialPrice = orderToFormValues(request).unitPrice;
  const priceChanged = (values.unitPrice ?? "") !== initialPrice && parsePrice(values.unitPrice ?? "") !== price;
  // Commande antérieure aux prix produit : le prix est par unité de la demande.
  const priceUnit = commercial?.priceUnit ?? request.quantity.unit;

  const submit = async (formValues: OrderFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(formValues);
    if (!error) return;
    const isConflict = isApiError(error) && error.code === "CONFLIT_VERSION";
    if (isConflict || !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  return (
    <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
      <Stack gap="md">
        <FormSubmitAlerts<RequestDetail>
          error={submitError}
          generalTitle={t("materials:order.generalError")}
          conflict={{
            title: t("materials:order.conflictTitle"),
            message: (current) => t("materials:order.conflictMessage", { name: current.updatedByName ?? "—" }),
            reloadLabel: t("materials:order.conflictReload"),
            onReload: (current) => {
              reset(orderToFormValues(current));
              onConflictReload?.(current);
              setSubmitError(null);
            },
          }}
        />

        <Text>{t("materials:order.intro")}</Text>

        <SimpleGrid cols={{ base: 1, sm: 2 }} spacing="md">
          <Controller
            control={control}
            name="supplierId"
            render={({ field }) => (
              <SupplierSelect
                label={t("materials:order.supplier")}
                placeholder={t("materials:order.supplierPlaceholder")}
                value={field.value === "" ? null : field.value}
                onChange={(supplier) => field.onChange(supplier?.id ?? "")}
                error={fieldError(errors.supplierId)}
              />
            )}
          />
          {withCommercial ? (
            <TextInput
              label={t("materials:order.purchaseOrderNumber")}
              dir="ltr"
              error={fieldError(errors.purchaseOrderNumber)}
              {...register("purchaseOrderNumber")}
            />
          ) : null}
          <Controller
            control={control}
            name="orderDate"
            render={({ field }) => (
              <DatePickerInput
                label={t("materials:order.orderDate")}
                description={t("materials:order.dateHelp")}
                required
                // La date de commande se fixe à la création ; le serveur ne la modifie pas ensuite.
                disabled
                maxDate={todayDateOnly()}
                valueFormat="DD/MM/YYYY"
                error={fieldError(errors.orderDate)}
                value={field.value}
                onChange={field.onChange}
              />
            )}
          />
          <Controller
            control={control}
            name="expectedDeliveryDate"
            render={({ field }) => (
              <DatePickerInput
                label={t("materials:order.expectedDate")}
                description={t("materials:order.dateHelp")}
                // Une date déjà posée se remplace, elle ne s'efface pas (écart n°11 du contrat).
                clearable={initialValues.expectedDeliveryDate === null}
                minDate={values.orderDate ?? undefined}
                valueFormat="DD/MM/YYYY"
                error={fieldError(errors.expectedDeliveryDate)}
                value={field.value}
                onChange={field.onChange}
              />
            )}
          />
        </SimpleGrid>
        {lateDays > 0 ? (
          <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="status">
            {t("materials:order.plannedAfterNeed", { count: lateDays })}
          </Alert>
        ) : null}

        <OrderLines
          showPrices={withCommercial}
          rows={[
            {
              id: request.id,
              number: request.number,
              product: productDisplay(request.product).name,
              quantity: request.quantity,
              priceField: (
                <Controller
                  control={control}
                  name="unitPrice"
                  render={({ field }) => (
                    <OrderPriceField
                      label={t("materials:order.priceFieldFor", { number: request.number })}
                      value={field.value}
                      unit={priceUnit}
                      onChange={field.onChange}
                      onReset={priceChanged && initialPrice !== "" ? () => setValue("unitPrice", initialPrice, { shouldValidate: true }) : undefined}
                      error={fieldError(errors.unitPrice)}
                    />
                  )}
                />
              ),
              // L'ancien montant ne vaut plus dès que le prix change.
              amount: priceChanged ? null : (commercial?.amount ?? null),
            },
          ]}
        />

        <Textarea
          label={t("materials:order.note")}
          description={`${t("materials:form.noteCounter", { count: ORDER_NOTE_MAX })} ${t("materials:order.noteWarning")}`}
          maxLength={ORDER_NOTE_MAX}
          autosize
          minRows={2}
          error={fieldError(errors.note)}
          {...register("note")}
        />
        <Text size="sm" c="dimmed">
          {priceChanged ? t("materials:order.recomputed") : t("materials:order.cannotErase")}
        </Text>

        <Group className="order-footer" justify="space-between" wrap="wrap">
          <OrderTotal total={withCommercial && !priceChanged ? commercial?.amount : undefined} />
          <Group justify="flex-end">
            <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSubmitting}>
              {t("common:actions.save")}
            </Button>
          </Group>
        </Group>
      </Stack>
    </form>
  );
};
