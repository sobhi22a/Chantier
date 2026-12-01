import { Anchor, Group, Paper, Stack, Text, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import { Ltr, QuantityText } from "@chantier-frontend/i18n";

import { groupNumber } from "../types/requestGroups";
import type { RequestDetail } from "../types/requestTypes";
import { RequestStatusBadge } from "./RequestBadges.component";
import { useProductDisplay } from "./RequestDetailView.component";

/** Toutes les lignes de la demande ouverte : où elles en sont, et leur fiche en un clic. */
export const RequestLines = ({ request, lineHref }: { request: RequestDetail; lineHref: (siteId: string, requestId: string) => string }) => {
  const { t } = useTranslation("materials");
  const productDisplay = useProductDisplay();
  const lines = request.lines ?? [];
  if (lines.length < 2) return null;

  return (
    <Paper withBorder radius="lg" p="md">
      <Stack gap="xs">
        <Title order={3} size="h5">
          {t("detail.lines", { number: groupNumber(request.number), count: lines.length })}
        </Title>
        {request.groupNote ? (
          <Text size="sm" c="dimmed">
            <bdi>{request.groupNote}</bdi>
          </Text>
        ) : null}
        <Stack gap={6} component="ul" m={0} p={0}>
          {lines.map((line) => (
            <Group component="li" key={line.id} justify="space-between" wrap="nowrap" gap="sm" className="draft-line">
              <Group gap="xs">
                {line.id === request.id ? (
                  <Text fw={800} size="sm" aria-current="true">
                    <Ltr>{line.number}</Ltr>
                  </Text>
                ) : (
                  <Anchor component={Link} to={lineHref(request.siteId, line.id)} size="sm" fw={600} aria-label={t("actions.openDetail", { number: line.number })}>
                    <Ltr>{line.number}</Ltr>
                  </Anchor>
                )}
                <Text size="sm">
                  <bdi>{productDisplay(line.product).name}</bdi>
                </Text>
                <Text size="sm" c="dimmed">
                  <QuantityText quantity={line.quantity} />
                </Text>
              </Group>
              <RequestStatusBadge status={line.status} />
            </Group>
          ))}
        </Stack>
      </Stack>
    </Paper>
  );
};
