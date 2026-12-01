import { Text, TextInput } from "@mantine/core";
import { useTranslation } from "react-i18next";

import type { MaterialRequestResponse } from "@chantier-frontend/api-core";
import { CURRENCY, formatAmount, useQuantityFormatter } from "@chantier-frontend/i18n";

export interface DeliveryPriceInputProps {
  value: string;
  onChange: (value: string) => void;
  /** Unité de la quantité reçue : le prix est celui d'une de ces unités. */
  unit: string;
  /** Demande livrée : le prix de sa commande est rappelé s'il existe. */
  request: MaterialRequestResponse | null;
  /** Un prix déjà enregistré se remplace mais ne s'efface pas. */
  alreadySet?: boolean;
  error?: string;
}

/** Prix unitaire facultatif d'une livraison. À n'afficher qu'avec `Prices.View` ; le montant est calculé par le serveur. */
export const DeliveryPriceInput = ({ value, onChange, unit, request, alreadySet = false, error }: DeliveryPriceInputProps) => {
  const { t } = useTranslation("materials");
  const { unitLabel } = useQuantityFormatter();
  const orderPrice = request?.order?.commercial?.unitPrice;
  // Commande antérieure aux prix produit : le prix est par unité de la demande.
  const orderUnit = request?.order?.commercial?.priceUnit ?? request?.quantity.unit;

  const description =
    request && orderPrice !== null && orderPrice !== undefined
      ? t("deliveries.form.orderPriceHelp", { price: formatAmount(orderPrice), unit: unitLabel(orderUnit ?? "", 1) })
      : unit === ""
        ? t("deliveries.form.priceHelpNoUnit")
        : t("deliveries.form.unitPriceHelp", { unit: unitLabel(unit, 1) });

  return (
    <TextInput
      label={t("deliveries.form.unitPrice")}
      description={alreadySet ? `${description} ${t("deliveries.form.priceKeep")}` : description}
      inputMode="decimal"
      dir="ltr"
      rightSection={
        <Text size="sm" c="dimmed">
          {CURRENCY}
        </Text>
      }
      rightSectionWidth={52}
      value={value}
      onChange={(event) => onChange(event.currentTarget.value)}
      error={error}
    />
  );
};
