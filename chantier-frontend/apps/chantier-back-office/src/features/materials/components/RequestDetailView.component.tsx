import { Alert, Group, Paper, SimpleGrid, Stack, Text, Title } from "@mantine/core";
import { IconAlertTriangle, IconArchive, IconCircleCheck, IconTruckDelivery } from "@tabler/icons-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { useZoneDirectoryQuery, useZonesGetQuery } from "@chantier-frontend/api-core";
import { formatDateOnly, formatDateTime, formatPercent, Ltr, pickLocalizedName, QuantityText, useLanguage } from "@chantier-frontend/i18n";

import type { RequestDetail } from "../types/requestTypes";
import { OverdueBadge, PriorityBadge, RequestStatusBadge, SubStatusBadge } from "./RequestBadges.component";
import { RequestDeliveriesList } from "./RequestDeliveriesList.component";
import { RequestLines } from "./RequestLines.component";
import { RequestOrderSummary } from "./RequestOrderSummary.component";
import { RequestHistory } from "./RequestHistory.component";
import { useZoneLabelText } from "./ZoneSelect.component";

import "./materials.style.scss";

const Field = ({ label, children }: { label: string; children: ReactNode }) => (
  <div className="request-field">
    <Text size="sm" c="dimmed">
      {label}
    </Text>
    <Text component="div" fw={700}>
      {children}
    </Text>
  </div>
);

const Panel = ({ children }: { children: ReactNode }) => (
  <Paper withBorder radius="lg" p="md">
    {children}
  </Paper>
);

/**
 * Zone d'une demande : lue dans l'annuaire du chantier (une lecture groupée partagée par toutes les lignes, revue R2-06), et
 * seulement si elle en est absente (chantier de plus de 1 000 zones) par son identifiant (cache RTK). « Non précisée » sans zone.
 */
export const RequestZoneText = ({ siteId, zoneId }: { siteId: string; zoneId: string | null | undefined }) => {
  const { t } = useTranslation("materials");
  const zoneLabel = useZoneLabelText();
  const directory = useZoneDirectoryQuery({ siteId }, { skip: !zoneId });
  const fromDirectory = zoneId ? directory.data?.[zoneId] : undefined;
  // Lecture individuelle : seulement quand l'annuaire est arrivé sans cette zone (ou en erreur).
  const needsFallback = Boolean(zoneId) && fromDirectory === undefined && !directory.isLoading && !directory.isUninitialized;
  const { data: single } = useZonesGetQuery({ siteId, zoneId: zoneId ?? "" }, { skip: !needsFallback });
  const zone = fromDirectory ?? single;
  if (!zoneId) return <>{t("list.noZone")}</>;
  return <bdi>{zone ? zoneLabel(zone) : "…"}</bdi>;
};

/** Nom du produit : catalogue dans la langue courante, ou nom libre marqué « Hors catalogue ». */
export const useProductDisplay = () => {
  const { t } = useTranslation("materials");
  const { language } = useLanguage();
  return (product: RequestDetail["product"]): { name: string; isFree: boolean } => {
    if (product.productId !== null && product.name) {
      return { name: pickLocalizedName({ name: product.name, nameAr: product.nameAr }, language), isFree: false };
    }
    return { name: product.freeName ?? t("list.otherProduct"), isFree: true };
  };
};

/** Contenu du tiroir de détail : champs, reste et écart avec unité, doublon, historique. Les actions sont dans le conteneur. */
export interface RequestDetailViewProps {
  request: RequestDetail;
  /** Adresse de la fiche d'une livraison (tiroir de la liste des livraisons). */
  deliveryHref: (siteId: string, deliveryId: string) => string;
  /** Adresse de la fiche d'une autre ligne de la même demande. */
  lineHref: (siteId: string, requestId: string) => string;
  /** Page du bon de commande de la demande. */
  purchaseOrderHref?: string;
}

export const RequestDetailView = ({ request, deliveryHref, lineHref, purchaseOrderHref }: RequestDetailViewProps) => {
  const { t } = useTranslation("materials");
  const productDisplay = useProductDisplay();
  const product = productDisplay(request.product);
  const neededBy = formatDateOnly(request.neededBy);
  const created = formatDateTime(request.createdAt);
  const updated = formatDateTime(request.updatedAt);
  const archived = formatDateTime(request.archivedAt);
  const reasonCode = request.statusReason?.code;

  return (
    <Stack gap="md">
      {/* Résumé : état, produit et quantité demandée. */}
      <Paper radius="lg" p="lg" withBorder className="request-summary">
        <Stack gap="md">
          <Group gap="xs">
            <RequestStatusBadge status={request.status} />
            <SubStatusBadge subStatus={request.subStatus} />
            <PriorityBadge priority={request.priority} />
            <OverdueBadge days={request.overdueDays} />
          </Group>
          <Group justify="space-between" align="flex-end" wrap="wrap" gap="md">
            <div>
              <Text size="sm" c="dimmed">
                {t("detail.fields.product")}
              </Text>
              <Text component="div" fw={700} size="xl">
                <bdi>{product.name}</bdi>
                {product.isFree ? ` (${t("detail.freeProduct")})` : ""}
              </Text>
            </div>
            <div className="request-summary__quantity">
              <Text size="sm">{t("detail.fields.quantity")}</Text>
              <Text component="div" fw={700} size="xl">
                <QuantityText quantity={request.quantity} />
              </Text>
            </div>
          </Group>
        </Stack>
      </Paper>

      {request.archivedAt ? (
        <Alert color="gray" variant="light" icon={<IconArchive aria-hidden />} role="note">
          {t("detail.archivedBanner", { name: request.archivedByName ?? "—", date: archived ?? "" })}
        </Alert>
      ) : null}
      {request.possibleDuplicateOf ? (
        <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="note">
          {t("detail.duplicate", { number: request.possibleDuplicateOf.number })}
        </Alert>
      ) : null}
      {request.hasDeliveryWithoutOrder ? (
        <Alert color="orange" variant="light" icon={<IconTruckDelivery aria-hidden />} role="note">
          {t("detail.withoutOrder")}
        </Alert>
      ) : null}
      {request.isSettled ? (
        <Alert color="green" variant="light" icon={<IconCircleCheck aria-hidden />} role="note">
          {t("detail.settled")}
        </Alert>
      ) : null}

      {request.receivedQuantity || request.remainingQuantity || request.variance ? (
        <SimpleGrid cols={{ base: 1, xs: 3 }} spacing="sm">
          {request.receivedQuantity ? (
            <div className="request-stat">
              <Field label={t("detail.fields.received")}>
                <QuantityText quantity={request.receivedQuantity} />
              </Field>
            </div>
          ) : null}
          {request.remainingQuantity ? (
            <div className="request-stat">
              <Field label={t("detail.fields.remaining")}>
                <QuantityText quantity={request.remainingQuantity} />
              </Field>
            </div>
          ) : null}
          {request.variance ? (
            <div className="request-stat">
              <Field label={t("detail.fields.variance")}>
                <QuantityText quantity={request.variance} />
                {/* Pourcentage calculé par le serveur : affiché tel quel, jamais recalculé. */}{" "}
                <Ltr>{formatPercent(request.variance.percent)}</Ltr>
              </Field>
            </div>
          ) : null}
        </SimpleGrid>
      ) : null}

      <Panel>
        <SimpleGrid cols={{ base: 1, xs: 2, sm: 3 }} spacing="sm">
          <Field label={t("detail.fields.site")}>{request.siteCode ? <Ltr>{request.siteCode}</Ltr> : "—"}</Field>
          <Field label={t("detail.fields.neededBy")}>{neededBy ? <Ltr>{neededBy}</Ltr> : "—"}</Field>
          <Field label={t("detail.fields.zone")}>
            <RequestZoneText siteId={request.siteId} zoneId={request.zoneId} />
          </Field>
          <Field label={t("detail.fields.requestedBy")}>{request.requestedByName ? <bdi>{request.requestedByName}</bdi> : "—"}</Field>
          {reasonCode ? (
            <Field label={t("detail.fields.statusReason")}>
              {t(`reasons.${reasonCode}`, { defaultValue: reasonCode })}
              {request.statusReason?.note ? ` — ${request.statusReason.note}` : ""}
            </Field>
          ) : null}
        </SimpleGrid>
        <Stack gap="sm" mt="sm">
          <Field label={t("detail.fields.note")}>{request.note ? <bdi>{request.note}</bdi> : t("detail.noNote")}</Field>
        </Stack>
      </Panel>

      {request.order ? (
        <Panel>
          <RequestOrderSummary order={request.order} quantity={request.quantity} purchaseOrderHref={purchaseOrderHref} />
        </Panel>
      ) : null}

      <RequestLines request={request} lineHref={lineHref} />

      {request.deliveries ? (
        <Panel>
          <Stack gap="sm">
            <RequestDeliveriesList deliveries={request.deliveries} detailHref={(delivery) => deliveryHref(request.siteId, delivery.id)} />
          </Stack>
        </Panel>
      ) : null}

      <Panel>
        <Title order={3} size="h4" mb="md">
          {t("detail.history")}
        </Title>
        <RequestHistory history={request.history ?? []} />
      </Panel>

      <Text size="sm" c="dimmed">
        {t("detail.createdBy", { name: request.createdByName ?? "—", date: created ?? "" })}
        {request.updatedAt ? ` · ${t("detail.updatedBy", { name: request.updatedByName ?? "—", date: updated ?? "" })}` : ""}
      </Text>
    </Stack>
  );
};
