import { Alert, Anchor, Group, Stack, Text, Title } from "@mantine/core";
import { IconAlertTriangle } from "@tabler/icons-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import type { OrderResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, Ltr, useQuantityFormatter, type QuantityValue } from "@chantier-frontend/i18n";

const Line = ({ label, children }: { label: string; children: ReactNode }) => (
  <Stack gap={0}>
    <Text size="sm" c="dimmed">
      {label}
    </Text>
    <Text component="div">{children}</Text>
  </Stack>
);

export interface RequestOrderSummaryProps {
  order: OrderResponse;
  /** Quantité de la demande : son unité sert à lire le prix d'une commande antérieure aux prix produit. */
  quantity: QuantityValue;
  /** Page du bon de commande ; absente d'une commande antérieure aux bons. */
  purchaseOrderHref?: string;
}

/**
 * Commande d'une demande : fournisseur, dates et, SEULEMENT si le serveur fournit `commercial` (permission `Prices.View`),
 * prix unitaire, montant, valeur reçue et référence externe. Le numéro du bon (BC) est visible de tous. Rien n'est déduit du
 * rôle ni recalculé ici.
 */
export const RequestOrderSummary = ({ order, quantity, purchaseOrderHref }: RequestOrderSummaryProps) => {
  const { t } = useTranslation("materials");
  const { unitLabel } = useQuantityFormatter();
  const orderDate = formatDateOnly(order.orderDate);
  const expected = formatDateOnly(order.expectedDeliveryDate);
  const commercial = order.commercial ?? null;

  return (
    <Stack gap="sm" aria-label={t("detail.orderTitle")} role="group">
      <Title order={3} size="h4">
        {t("detail.orderTitle")}
      </Title>
      {order.plannedAfterNeedDays > 0 ? (
        <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="note">
          {t("order.plannedAfterNeed", { count: order.plannedAfterNeedDays })}
        </Alert>
      ) : null}
      <Group align="flex-start" grow wrap="wrap">
        {order.number ? (
          <Line label={t("order.summary.number")}>
            {purchaseOrderHref ? (
              <Group component="span" gap="sm" wrap="wrap">
                <Anchor component={Link} to={purchaseOrderHref} fw={700} aria-label={t("purchaseOrder.open", { number: order.number })}>
                  <Ltr>{order.number}</Ltr>
                </Anchor>
                <Anchor component={Link} to={`${purchaseOrderHref}?print=1`} size="sm" aria-label={t("purchaseOrder.printNumber", { number: order.number })}>
                  {t("purchaseOrder.printShort")}
                </Anchor>
              </Group>
            ) : (
              <Text component="span" fw={700}>
                <Ltr>{order.number}</Ltr>
              </Text>
            )}
          </Line>
        ) : null}
        <Line label={t("order.summary.supplier")}>{order.supplierName ? <bdi>{order.supplierName}</bdi> : "—"}</Line>
        <Line label={t("order.summary.orderDate")}>{orderDate ? <Ltr>{orderDate}</Ltr> : "—"}</Line>
        <Line label={t("order.summary.expectedDate")}>{expected ? <Ltr>{expected}</Ltr> : t("order.summary.notSet")}</Line>
      </Group>
      {commercial ? (
        <Group align="flex-start" grow wrap="wrap">
          <Line label={t("order.summary.unitPrice")}>
            {commercial.unitPrice === null ? (
              t("order.summary.toFill")
            ) : (
              t("order.summary.perUnit", { price: formatAmount(commercial.unitPrice), unit: unitLabel(commercial.priceUnit ?? quantity.unit, 1) })
            )}
          </Line>
          <Line label={t("order.summary.amount")}>{commercial.amount === null ? "—" : <Ltr>{formatAmount(commercial.amount)}</Ltr>}</Line>
          <Line label={t("order.summary.receivedValue")}>
            {commercial.receivedValue === null ? "—" : <Ltr>{formatAmount(commercial.receivedValue)}</Ltr>}
          </Line>
          <Line label={t("order.summary.purchaseOrderNumber")}>
            {commercial.purchaseOrderNumber ? <Ltr>{commercial.purchaseOrderNumber}</Ltr> : "—"}
          </Line>
        </Group>
      ) : null}
      {order.note ? (
        <Line label={t("order.summary.note")}>
          <bdi>{order.note}</bdi>
        </Line>
      ) : null}
    </Stack>
  );
};
