import { ActionIcon, Group, Paper, Stack, Text } from "@mantine/core";
import { IconX } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";

import { formatDateOnly, Ltr, useQuantityFormatter } from "@chantier-frontend/i18n";

import { normalizeQuantityText } from "../types/quantityMirror";
import type { RequestFormValues } from "../types/requestForm.zod";
import { PriorityBadge } from "./RequestBadges.component";

export interface DraftLine {
  key: string;
  productName: string;
  values: RequestFormValues;
}

/** Produits déjà ajoutés à la demande en cours de saisie : produit, quantité avec son unité, date, urgence, et « Retirer ». */
export const RequestDraftLines = ({ lines, onRemove }: { lines: readonly DraftLine[]; onRemove: (key: string) => void }) => {
  const { t } = useTranslation("materials");
  const { quantityText } = useQuantityFormatter();

  return (
    <Stack gap="xs" component="ol" aria-label={t("form.lines")} m={0} p={0}>
      {lines.map((line, index) => (
        <Paper component="li" withBorder radius="md" p="xs" key={line.key} className="draft-line">
          <Group justify="space-between" wrap="nowrap" gap="sm">
            <div>
              <Group gap={6} wrap="nowrap">
                <Text size="sm" c="dimmed">
                  {index + 1}
                </Text>
                <Text fw={700} size="sm">
                  <bdi>{line.productName}</bdi>
                </Text>
              </Group>
              <Group gap="xs">
                <Text size="sm">{quantityText({ value: Number(normalizeQuantityText(line.values.quantity)), unit: line.values.unit })}</Text>
                <Text size="sm" c="dimmed">
                  <Ltr>{formatDateOnly(line.values.neededBy) ?? "—"}</Ltr>
                </Text>
                {line.values.priority === "Normal" ? null : <PriorityBadge priority={line.values.priority} />}
              </Group>
            </div>
            <ActionIcon variant="subtle" color="red" size="lg" aria-label={t("form.removeLine", { line: index + 1 })} onClick={() => onRemove(line.key)}>
              <IconX size={16} aria-hidden />
            </ActionIcon>
          </Group>
        </Paper>
      ))}
    </Stack>
  );
};
