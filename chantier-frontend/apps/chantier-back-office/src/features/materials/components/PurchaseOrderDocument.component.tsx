import { Group, Stack, Table, Text, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";

import type { PurchaseOrderDetailResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, formatNumber, Ltr, pickLocalizedName, type Language } from "@chantier-frontend/i18n";

import { RequestStatusBadge } from "./RequestBadges.component";
import { usePurchaseOrderTexts } from "./usePurchaseOrderTexts";

export interface PurchaseOrderDocumentProps {
  order: PurchaseOrderDetailResponse;
  /** Langue du document, qui peut différer de celle de l'écran (bon remis au fournisseur). */
  language: Language;
  withPrices: boolean;
  /** Colonnes de suivi (reste à livrer) : à l'écran seulement, pas sur le bon remis au fournisseur. */
  showProgress?: boolean;
  /** Cadre « Cachet et signature » du document imprimé. */
  signature?: boolean;
}

/** Contenu d'un bon de commande : en-tête, lignes (quantités avec unité) et, avec les prix, total calculé par le serveur. */
export const PurchaseOrderDocument = ({ order, language, withPrices, showProgress = false, signature = false }: PurchaseOrderDocumentProps) => {
  const { i18n } = useTranslation();
  const t = i18n.getFixedT(language, "materials");
  const { productName, quantity, unitName } = usePurchaseOrderTexts(language);
  const digits = (value: number) => formatNumber(value, { maximumFractionDigits: 3 });
  const commercial = withPrices ? (order.commercial ?? null) : null;
  const site = pickLocalizedName({ name: order.siteName, nameAr: order.siteNameAr ?? null }, language);
  const date = formatDateOnly(order.orderDate) ?? "—";

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-start" wrap="wrap">
        <Stack gap={4}>
          <Text size="sm" c="dimmed">
            {t("purchaseOrder.supplier")}
          </Text>
          <Text fw={700} size="lg">
            <bdi>{order.supplierName ?? "—"}</bdi>
          </Text>
          {order.supplierPhone ? (
            <Text size="sm">
              <Ltr>{order.supplierPhone}</Ltr>
            </Text>
          ) : null}
        </Stack>
        <Stack gap={4}>
          <Text size="sm" c="dimmed">
            {t("purchaseOrder.site")}
          </Text>
          <Text fw={700}>
            <Ltr>{order.siteCode}</Ltr> · <bdi>{site}</bdi>
          </Text>
          <Text size="sm">
            {t("purchaseOrder.orderDate")} : <Ltr>{date}</Ltr>
          </Text>
        </Stack>
      </Group>

      {order.lines.length === 0 ? (
        <Text c="dimmed">{t("purchaseOrder.empty")}</Text>
      ) : (
        <Table.ScrollContainer minWidth={commercial ? 800 : 600}>
          <Table withTableBorder withColumnBorders>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("purchaseOrder.columns.number")}</Table.Th>
                <Table.Th>{t("purchaseOrder.columns.product")}</Table.Th>
                <Table.Th>{t("purchaseOrder.columns.quantity")}</Table.Th>
                <Table.Th>{t("purchaseOrder.columns.unit")}</Table.Th>
                {showProgress ? <Table.Th>{t("purchaseOrder.columns.remaining")}</Table.Th> : null}
                <Table.Th>{t("purchaseOrder.columns.expected")}</Table.Th>
                {showProgress ? <Table.Th>{t("purchaseOrder.columns.status")}</Table.Th> : null}
                {commercial ? <Table.Th>{t("purchaseOrder.columns.unitPrice")}</Table.Th> : null}
                {commercial ? <Table.Th>{t("purchaseOrder.columns.amount")}</Table.Th> : null}
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {order.lines.map((line) => {
                const price = line.order?.commercial?.unitPrice ?? null;
                const amount = line.order?.commercial?.amount ?? null;
                const expected = formatDateOnly(line.order?.expectedDeliveryDate);
                return (
                  <Table.Tr key={line.id}>
                    <Table.Td fw={700}>
                      <Ltr>{line.number}</Ltr>
                    </Table.Td>
                    <Table.Td>
                      <bdi>{productName(line.product)}</bdi>
                      {line.order?.note ? (
                        <Text inherit c="dimmed">
                          <bdi>{line.order.note}</bdi>
                        </Text>
                      ) : null}
                    </Table.Td>
                    <Table.Td>
                      <Ltr>{digits(line.quantity.value)}</Ltr>
                    </Table.Td>
                    <Table.Td>{unitName(line.quantity.unit, line.quantity.value)}</Table.Td>
                    {showProgress ? <Table.Td>{line.remainingQuantity ? quantity(line.remainingQuantity) : "—"}</Table.Td> : null}
                    <Table.Td>{expected ? <Ltr>{expected}</Ltr> : "—"}</Table.Td>
                    {showProgress ? (
                      <Table.Td>
                        <RequestStatusBadge status={line.status} />
                      </Table.Td>
                    ) : null}
                    {commercial ? (
                      <Table.Td>
                        {price === null
                          ? "—"
                          : t("order.summary.perUnit", { price: formatAmount(price), unit: unitName(line.order?.commercial?.priceUnit ?? line.quantity.unit) })}
                      </Table.Td>
                    ) : null}
                    {commercial ? <Table.Td>{amount === null ? "—" : <Ltr>{formatAmount(amount)}</Ltr>}</Table.Td> : null}
                  </Table.Tr>
                );
              })}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      )}

      {commercial ? (
        <Stack gap={2} align="flex-end">
          <Title order={3} size="h4">
            {t("purchaseOrder.total", { amount: formatAmount(commercial.total) })}
          </Title>
          {commercial.unpricedLineCount > 0 ? (
            <Text size="sm">{t("purchaseOrder.unpriced", { count: commercial.unpricedLineCount })}</Text>
          ) : null}
        </Stack>
      ) : null}

      {signature ? (
        <Group justify="flex-end" mt="xl">
          <Text>{t("purchaseOrder.signature")}</Text>
        </Group>
      ) : null}
    </Stack>
  );
};
