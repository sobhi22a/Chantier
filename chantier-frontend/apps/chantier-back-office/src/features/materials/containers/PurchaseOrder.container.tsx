import { Anchor, Button, Checkbox, Group, Paper, SegmentedControl, Stack, Text, Title, VisuallyHidden } from "@mantine/core";
import { IconArrowLeft, IconBrandWhatsapp, IconCopy, IconPrinter, IconTruckDelivery } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Link, useSearchParams } from "react-router-dom";

import { useApiErrorMessage, usePurchaseOrdersGetQuery, type PurchaseOrderDetailResponse } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { formatDateOnly, pickLocalizedName, useLanguage, type Language } from "@chantier-frontend/i18n";
import { GenericErrorComponent, GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { BACK_OFFICE_ROUTES } from "../../../app/providers/router/navigationRoutes";
import { PurchaseOrderDocument } from "../components/PurchaseOrderDocument.component";
import { PurchaseOrderPrint } from "../components/PurchaseOrderPrint.component";
import { usePurchaseOrderTexts } from "../components/usePurchaseOrderTexts";
import { remainingLines, whatsappLink, whatsappNumber } from "../types/purchaseOrder";
import { GroupDeliveryModalContainer } from "./GroupDeliveryModal.container";
import { useReceptionPrompt } from "./useReceptionPrompt";

export interface PurchaseOrderContainerProps {
  siteId: string;
  purchaseOrderId: string;
}

/**
 * Un bon de commande en entier : le relire, l'imprimer en français ou en arabe, l'envoyer au fournisseur, et saisir « Tout
 * livré » (les quantités restantes sont préremplies). Prix, total et téléphone n'apparaissent que si le serveur les donne.
 */
export const PurchaseOrderContainer = ({ siteId, purchaseOrderId }: PurchaseOrderContainerProps) => {
  const { describe } = useApiErrorMessage();
  const { data: order, isLoading, isError, error, refetch } = usePurchaseOrdersGetQuery({ siteId, purchaseOrderId });

  if (isLoading) return <GenericLoaderComponent />;
  if (isError || !order) return <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} />;
  return <PurchaseOrderView order={order} />;
};

const PurchaseOrderView = ({ order }: { order: PurchaseOrderDetailResponse }) => {
  const { t, i18n } = useTranslation(["materials", "common"]);
  const { language } = useLanguage();
  const { can } = usePermissions();
  const { showNotification } = useNotifications();
  const reception = useReceptionPrompt();
  const [chosenLanguage, setChosenLanguage] = useState<Language | null>(null);
  const [withPrices, setWithPrices] = useState(true);
  // « Imprimer le bon » depuis une demande ouvre cette page avec `?print=1` : l'impression se lance tout de suite.
  const [searchParams, setSearchParams] = useSearchParams();
  const [printing, setPrinting] = useState(() => searchParams.get("print") === "1" && order.lines.length > 0);
  const printed = () => {
    setPrinting(false);
    if (searchParams.has("print")) setSearchParams({}, { replace: true });
  };
  /** Les lignes à livrer sont figées à l'ouverture : la saisie ne change pas pendant qu'elle s'enregistre. */
  const [delivering, setDelivering] = useState<PurchaseOrderDetailResponse["lines"] | null>(null);
  const documentLanguage = chosenLanguage ?? language;
  const { quantity, productName } = usePurchaseOrderTexts(documentLanguage);

  const remaining = remainingLines(order);
  const phone = whatsappNumber(order.supplierPhone);

  /** Texte envoyé au fournisseur : numéro, date, chantier et quantités avec leur unité, jamais de prix. */
  const shareText = (): string => {
    const text = i18n.getFixedT(documentLanguage, "materials");
    const site = pickLocalizedName({ name: order.siteName, nameAr: order.siteNameAr ?? null }, documentLanguage);
    return [
      text("purchaseOrder.shareHeader", { number: order.number, date: formatDateOnly(order.orderDate) ?? "—" }),
      text("purchaseOrder.shareSite", { site: `${order.siteCode} · ${site}` }),
      ...order.lines.map((line) => {
        const row = text("purchaseOrder.shareLine", { product: productName(line.product), quantity: quantity(line.quantity) });
        const expected = formatDateOnly(line.order?.expectedDeliveryDate);
        return expected ? `${row} (${text("purchaseOrder.shareExpected", { date: expected })})` : row;
      }),
    ].join("\n");
  };

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(shareText());
      showNotification({ type: "success", message: t("materials:purchaseOrder.copied") });
    } catch {
      showNotification({ type: "error", message: t("materials:purchaseOrder.copyFailed") });
    }
  };

  return (
    <Stack gap="md">
      <Anchor component={Link} to={BACK_OFFICE_ROUTES.MATERIAL_REQUESTS} size="sm">
        <Group gap={4} component="span">
          <IconArrowLeft size={14} className="rtl-flip" aria-hidden />
          {t("materials:purchaseOrder.back")}
        </Group>
      </Anchor>
      <title>{t("materials:purchaseOrder.title", { number: order.number })}</title>
      <Group justify="flex-end" wrap="wrap">
        <VisuallyHidden>
          <Title order={1}>{t("materials:purchaseOrder.title", { number: order.number })}</Title>
        </VisuallyHidden>
        {can("Deliveries.Create") && remaining.length > 0 ? (
          <Button size="md" leftSection={<IconTruckDelivery size={18} aria-hidden />} onClick={() => setDelivering(remaining)}>
            {t("materials:purchaseOrder.allDelivered")}
          </Button>
        ) : null}
      </Group>

      <Paper withBorder radius="lg" p="md">
        <PurchaseOrderDocument order={order} language={language} withPrices showProgress />
      </Paper>

      {order.lines.length > 0 ? (
        <Paper withBorder radius="lg" p="md">
          <Stack gap="sm">
            <Group gap="md" wrap="wrap">
              <Text size="sm">{t("materials:purchaseOrder.documentLanguage")}</Text>
              <SegmentedControl
                aria-label={t("materials:purchaseOrder.documentLanguage")}
                value={documentLanguage}
                onChange={(value) => setChosenLanguage(value === "ar" ? "ar" : "fr")}
                data={[
                  { value: "fr", label: "Français" },
                  { value: "ar", label: "العربية" },
                ]}
              />
              {order.commercial ? (
                <Checkbox label={t("materials:purchaseOrder.withPrices")} checked={withPrices} onChange={(event) => setWithPrices(event.currentTarget.checked)} />
              ) : null}
            </Group>
            <Group gap="sm" wrap="wrap">
              <Button leftSection={<IconPrinter size={16} aria-hidden />} onClick={() => setPrinting(true)}>
                {t("materials:purchaseOrder.print")}
              </Button>
              {phone ? (
                <Button
                  component="a"
                  variant="default"
                  href={whatsappLink(phone, shareText())}
                  target="_blank"
                  rel="noopener noreferrer"
                  leftSection={<IconBrandWhatsapp size={16} aria-hidden />}
                >
                  {t("materials:purchaseOrder.whatsapp")}
                </Button>
              ) : null}
              <Button variant="default" leftSection={<IconCopy size={16} aria-hidden />} onClick={() => void copy()}>
                {t("materials:purchaseOrder.copy")}
              </Button>
            </Group>
          </Stack>
        </Paper>
      ) : null}

      {printing ? <PurchaseOrderPrint order={order} language={documentLanguage} withPrices={withPrices} onDone={printed} /> : null}
      {delivering ? (
        <GroupDeliveryModalContainer
          siteId={order.siteId}
          prefill={{ title: t("materials:deliveries.group.allTitle", { number: order.number }), supplierId: order.supplierId, requests: delivering }}
          onSaved={(saved) => void reception.offer(saved)}
          onClose={() => setDelivering(null)}
        />
      ) : null}
      {reception.dialog}
    </Stack>
  );
};
