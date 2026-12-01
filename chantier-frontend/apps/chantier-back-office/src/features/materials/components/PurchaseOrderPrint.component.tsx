import { Stack, Title } from "@mantine/core";
import { useEffect, useRef } from "react";
import { createPortal } from "react-dom";
import { useTranslation } from "react-i18next";

import type { PurchaseOrderDetailResponse } from "@chantier-frontend/api-core";
import { getDirection, type Language } from "@chantier-frontend/i18n";

import { PurchaseOrderDocument } from "./PurchaseOrderDocument.component";

export interface PurchaseOrderPrintProps {
  order: PurchaseOrderDetailResponse;
  language: Language;
  withPrices: boolean;
  onDone: () => void;
}

/**
 * Bon de commande imprimé ou enregistré en PDF : une feuille visible à l'impression seulement, dans la langue et le sens
 * choisis, puis la fenêtre d'impression du navigateur. Le titre sert de nom de fichier.
 */
export const PurchaseOrderPrint = ({ order, language, withPrices, onDone }: PurchaseOrderPrintProps) => {
  const { i18n } = useTranslation();
  const title = i18n.getFixedT(language, "materials")("purchaseOrder.title", { number: order.number });
  const done = useRef(onDone);
  done.current = onDone;

  useEffect(() => {
    const previous = document.title;
    document.title = `${order.number}-${order.siteCode}`;
    const finished = () => done.current();
    window.addEventListener("afterprint", finished);
    // Après l'affichage de la feuille.
    const timer = window.setTimeout(() => window.print(), 0);
    return () => {
      window.clearTimeout(timer);
      window.removeEventListener("afterprint", finished);
      document.title = previous;
    };
  }, [order.number, order.siteCode]);

  return createPortal(
    <div className="print-sheet" dir={getDirection(language)} lang={language}>
      <Stack gap="md">
        <Title order={1} size="h2">
          {title}
        </Title>
        <PurchaseOrderDocument order={order} language={language} withPrices={withPrices} signature />
      </Stack>
    </div>,
    document.body,
  );
};
