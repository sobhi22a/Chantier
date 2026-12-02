import { Stack, Text, TextInput } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { formatAmount, Ltr } from "@chantier-frontend/i18n";

import { parseDinars } from "../types/cashTypes";

export interface AmountFieldProps {
  label: string;
  value: string;
  onChange: (value: string) => void;
  error?: string;
  /** Montant de départ lu par le lecteur d'écran avec le champ (par défaut : « en dinars, pas en centimes »). */
  description?: string;
  autoFocus?: boolean;
}

/**
 * Montant en dinars (CA-CAI-003.3) : « 12500,50 » et « 12500.50 » donnent 12 500,50. Le montant formaté s'affiche en grand sous le
 * champ avec le rappel « en dinars, pas en centimes » : on compte souvent en centimes (5 000 DA se dit « 500 000 »).
 */
export const AmountField = ({ label, value, onChange, error, description, autoFocus = false }: AmountFieldProps) => {
  const { t } = useTranslation("cash");
  const parsed = parseDinars(value);

  return (
    <Stack gap={4}>
      <TextInput
        label={label}
        description={description ?? t("form.amountHelp")}
        required
        inputMode="decimal"
        dir="ltr"
        data-autofocus={autoFocus ? true : undefined}
        value={value}
        onChange={(event) => onChange(event.currentTarget.value)}
        error={error}
      />
      {parsed !== null ? (
        <Text fz={24} fw={800} aria-live="polite" aria-label={t("form.amountPreview", { amount: formatAmount(parsed) })}>
          <Ltr>{formatAmount(parsed)}</Ltr>
        </Text>
      ) : null}
    </Stack>
  );
};
