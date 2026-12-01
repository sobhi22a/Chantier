import { Button, Group, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { useCrossSiteRequestsListQuery } from "@chantier-frontend/api-core";

import type { RequestFormValues } from "../types/requestForm.zod";
import { useProductDisplay } from "./RequestDetailView.component";

const SCANNED = 30;
const SHOWN = 6;

export interface RecentProduct {
  productId: string;
  unit: RequestFormValues["unit"];
}

/**
 * Produits demandés récemment sur le chantier, en un clic avec la dernière unité utilisée. Lus parmi les demandes en cours ;
 * rien ne s'affiche tant qu'il n'y en a pas.
 */
export const RecentProducts = ({ siteId, onPick }: { siteId: string; onPick: (product: RecentProduct) => void }) => {
  const { t } = useTranslation("materials");
  const productDisplay = useProductDisplay();
  const { data } = useCrossSiteRequestsListQuery({ siteId, sort: "-createdAt", pageSize: SCANNED });

  const recent = new Map<string, { name: string; unit: RequestFormValues["unit"] }>();
  for (const request of data?.items ?? []) {
    const { productId } = request.product;
    if (!productId || request.siteId !== siteId || recent.has(productId) || recent.size >= SHOWN) continue;
    recent.set(productId, { name: productDisplay(request.product).name, unit: request.quantity.unit });
  }
  if (recent.size === 0) return null;

  return (
    <Group gap="xs" role="group" aria-label={t("form.recent")}>
      <Text size="sm" c="dimmed">
        {t("form.recent")}
      </Text>
      {[...recent.entries()].map(([productId, product]) => (
        <Button key={productId} type="button" variant="default" size="compact-md" onClick={() => onPick({ productId, unit: product.unit })}>
          <bdi>{product.name}</bdi>
        </Button>
      ))}
    </Group>
  );
};
