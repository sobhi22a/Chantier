import { Button, Stack, Table, Text, TextInput } from "@mantine/core";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { CURRENCY, formatAmount, formatNumber, Ltr, useQuantityFormatter } from "@chantier-frontend/i18n";

const MAX_DECIMALS = 3;

export interface OrderPriceFieldProps {
  /** Nom accessible du champ, qui désigne la demande. */
  label: string;
  value: string;
  onChange: (value: string) => void;
  /** Unité chiffrée par le prix : toujours dite à côté. */
  unit: string;
  /** Prix de la fiche produit, rappelé quand la saisie s'en écarte. */
  sheetPrice?: number | null;
  /** Présent quand le prix a été changé : revient au prix de la fiche. */
  onReset?: () => void;
  error?: string;
}

/** Prix unitaire d'une ligne de commande : prérempli par le serveur, modifiable pour cette commande seulement. */
export const OrderPriceField = ({ label, value, onChange, unit, sheetPrice, onReset, error }: OrderPriceFieldProps) => {
  const { t } = useTranslation("materials");
  const { unitLabel } = useQuantityFormatter();

  return (
    <Stack gap={4} align="flex-start">
      <TextInput
        aria-label={label}
        description={t("order.perUnitOnly", { unit: unitLabel(unit, 1) })}
        inputMode="decimal"
        dir="ltr"
        w={190}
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
      {onReset ? (
        <>
          {sheetPrice === null || sheetPrice === undefined ? null : (
            <Text size="sm" c="orange.9">
              {t("order.sheetPrice", { price: formatAmount(sheetPrice) })}
            </Text>
          )}
          <Button variant="subtle" size="compact-sm" onClick={onReset}>
            {t("order.resetPrice")}
          </Button>
        </>
      ) : null}
    </Stack>
  );
};

export interface OrderLineRow {
  id: string;
  number: string;
  product: string;
  quantity: { value: number; unit: string };
  /** Fournisseur de la ligne, en répartition par fournisseur. */
  supplier?: ReactNode;
  /** Prix en lecture seule, avec l'unité qu'il chiffre ; ignoré quand `priceField` est fourni. */
  price?: { unitPrice: number; priceUnit: string } | null;
  /** Champ de saisie du prix de la ligne. */
  priceField?: ReactNode;
  /** Montant calculé par le serveur. */
  amount?: number | null;
  /** Ce qui empêche de commander la ligne, avec les actions possibles. */
  problem?: ReactNode;
}

export interface OrderLinesProps {
  rows: readonly OrderLineRow[];
  showSupplier?: boolean;
  /** Colonnes de prix et de montant : seulement avec `Prices.View`. */
  showPrices: boolean;
}

/** Lignes d'une commande, toujours en tableau, même pour une seule demande. Aucun calcul : le serveur donne les montants. */
export const OrderLines = ({ rows, showSupplier = false, showPrices }: OrderLinesProps) => {
  const { t } = useTranslation("materials");
  const { unitLabel } = useQuantityFormatter();

  return (
    <Table.ScrollContainer minWidth={showPrices ? 800 : 520}>
      <Table withTableBorder withColumnBorders verticalSpacing="sm">
        <Table.Thead>
          <Table.Tr>
            <Table.Th>{t("order.table.request")}</Table.Th>
            <Table.Th>{t("order.table.product")}</Table.Th>
            <Table.Th ta="end">{t("order.table.quantity")}</Table.Th>
            <Table.Th>{t("order.table.unit")}</Table.Th>
            {showSupplier ? <Table.Th>{t("order.table.supplier")}</Table.Th> : null}
            {showPrices ? <Table.Th>{t("order.table.unitPrice")}</Table.Th> : null}
            {showPrices ? <Table.Th ta="end">{t("order.table.amount")}</Table.Th> : null}
          </Table.Tr>
        </Table.Thead>
        <Table.Tbody>
          {rows.map((row) => (
            <Table.Tr key={row.id}>
              <Table.Td fw={700}>
                <Ltr>{row.number}</Ltr>
              </Table.Td>
              <Table.Td>
                <Stack gap={4} align="flex-start">
                  <bdi>{row.product}</bdi>
                  {showPrices ? null : row.problem}
                </Stack>
              </Table.Td>
              <Table.Td ta="end">
                <Ltr>{formatNumber(row.quantity.value, { maximumFractionDigits: MAX_DECIMALS })}</Ltr>
              </Table.Td>
              <Table.Td>{unitLabel(row.quantity.unit, row.quantity.value)}</Table.Td>
              {showSupplier ? <Table.Td>{row.supplier}</Table.Td> : null}
              {!showPrices ? null : row.problem ? (
                <Table.Td colSpan={2}>{row.problem}</Table.Td>
              ) : (
                <>
                  <Table.Td>
                    {row.priceField ??
                      (row.price ? t("order.summary.perUnit", { price: formatAmount(row.price.unitPrice), unit: unitLabel(row.price.priceUnit, 1) }) : "—")}
                  </Table.Td>
                  <Table.Td ta="end" fw={600}>
                    {row.amount === null || row.amount === undefined ? "—" : <Ltr>{formatAmount(row.amount)}</Ltr>}
                  </Table.Td>
                </>
              )}
            </Table.Tr>
          ))}
        </Table.Tbody>
      </Table>
    </Table.ScrollContainer>
  );
};

/** Total de la commande, calculé par le serveur ; les lignes sans montant sont dites à part, jamais devinées. */
export const OrderTotal = ({ total, missing = 0 }: { total: number | null | undefined; missing?: number }) => {
  const { t } = useTranslation("materials");
  if (total === null || total === undefined) return <span />;
  return (
    <Stack gap={0}>
      <Text fw={700} size="xl" role="status">
        {t("order.total", { amount: formatAmount(total) })}
      </Text>
      {missing > 0 ? (
        <Text size="sm" c="orange.9">
          {t("order.totalMissing", { count: missing })}
        </Text>
      ) : null}
    </Stack>
  );
};
