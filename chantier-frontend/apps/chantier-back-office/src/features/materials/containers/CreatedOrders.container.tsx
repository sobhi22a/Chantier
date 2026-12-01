import { Alert, Button, Group, Paper, Stack, Text } from "@mantine/core";
import { IconCircleCheck, IconPrinter } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import { usePurchaseOrdersGetQuery, type PurchaseOrderDetailResponse } from "@chantier-frontend/api-core";
import { formatAmount, Ltr, useLanguage } from "@chantier-frontend/i18n";

import { purchaseOrderPath } from "../../../app/providers/router/navigationRoutes";
import { PurchaseOrderPrint } from "../components/PurchaseOrderPrint.component";

export interface CreatedOrder {
  id: string;
  siteId: string;
  number: string;
}

const CreatedOrderRow = ({ order, onPrint }: { order: CreatedOrder; onPrint: (detail: PurchaseOrderDetailResponse) => void }) => {
  const { t } = useTranslation("materials");
  const { data } = usePurchaseOrdersGetQuery({ siteId: order.siteId, purchaseOrderId: order.id });

  return (
    <Paper withBorder radius="md" p="sm">
      <Group justify="space-between" wrap="wrap">
        <Stack gap={0}>
          <Text fw={700}>
            <Ltr>{order.number}</Ltr>
            {data?.supplierName ? (
              <>
                {" · "}
                <bdi>{data.supplierName}</bdi>
              </>
            ) : null}
          </Text>
          {data?.commercial ? <Text>{t("purchaseOrder.total", { amount: formatAmount(data.commercial.total) })}</Text> : null}
        </Stack>
        <Group gap="sm">
          <Button
            leftSection={<IconPrinter size={16} aria-hidden />}
            loading={!data}
            aria-label={t("purchaseOrder.printNumber", { number: order.number })}
            onClick={() => data && onPrint(data)}
          >
            {t("purchaseOrder.printShort")}
          </Button>
          <Button
            component={Link}
            to={purchaseOrderPath(order.siteId, order.id)}
            variant="default"
            aria-label={t("purchaseOrder.open", { number: order.number })}
          >
            {t("purchaseOrder.openShort")}
          </Button>
        </Group>
      </Group>
    </Paper>
  );
};

/** Bons qui viennent d'être créés : total du serveur, impression immédiate (dans la langue de l'écran) et lien vers le bon. */
export const CreatedOrdersContainer = ({ orders }: { orders: readonly CreatedOrder[] }) => {
  const { t } = useTranslation("materials");
  const { language } = useLanguage();
  const [printing, setPrinting] = useState<PurchaseOrderDetailResponse | null>(null);

  return (
    <Stack gap="sm">
      <Alert color="green" variant="light" icon={<IconCircleCheck aria-hidden />} role="status">
        {t("order.done", { count: orders.length })}
      </Alert>
      {orders.map((order) => (
        <CreatedOrderRow key={order.id} order={order} onPrint={setPrinting} />
      ))}
      {printing ? <PurchaseOrderPrint order={printing} language={language} withPrices onDone={() => setPrinting(null)} /> : null}
    </Stack>
  );
};
