import { Checkbox, Group, Table, Text } from "@mantine/core";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import { Ltr } from "@chantier-frontend/i18n";

import { useRequestStatusDisplay } from "../containers/useRequestStatusDisplay";
import type { RequestGroupRows } from "../types/requestGroups";

export interface RequestGroupRowProps {
  group: RequestGroupRows;
  /** Colonnes couvertes par le résumé (hors case à cocher et actions). */
  columns: number;
  selection?: { checked: boolean; indeterminate: boolean; disabled: boolean; onChange: (checked: boolean) => void };
  /** Cellule d'actions de la demande entière ; absente : la colonne n'existe pas. */
  actions?: ReactNode;
  hasActionsColumn: boolean;
}

/** En-tête d'une demande de plusieurs lignes : numéro, nombre de produits, où elles en sont, remarque générale. */
export const RequestGroupRow = ({ group, columns, selection, actions, hasActionsColumn }: RequestGroupRowProps) => {
  const { t } = useTranslation("materials");
  const display = useRequestStatusDisplay();
  const head = group.rows[0];
  const statuses = head?.groupStatuses ?? [];

  return (
    <Table.Tr className="requests-table__group">
      {selection ? (
        <Table.Td>
          <Checkbox
            aria-label={t("list.selectGroup", { number: group.number })}
            checked={selection.checked}
            indeterminate={selection.indeterminate}
            disabled={selection.disabled}
            onChange={(event) => selection.onChange(event.currentTarget.checked)}
          />
        </Table.Td>
      ) : null}
      <Table.Td colSpan={columns}>
        <Group gap="sm">
          <Text fw={800}>
            <Ltr>{group.number}</Ltr>
          </Text>
          <Text size="sm" fw={600}>
            {t("list.groupLines", { count: group.lineCount })}
          </Text>
          {group.rows.length < group.lineCount ? (
            <Text size="sm" c="dimmed">
              {t("list.groupShown", { shown: group.rows.length, count: group.lineCount })}
            </Text>
          ) : null}
          {statuses.length > 0 ? (
            <Text size="sm" c="dimmed">
              {statuses.map((entry) => t("list.groupStatus", { count: entry.count, status: display.label(entry.status) })).join(" · ")}
            </Text>
          ) : null}
          {head?.groupNote ? (
            <Text size="sm" c="dimmed" fs="italic">
              <bdi>{head.groupNote}</bdi>
            </Text>
          ) : null}
        </Group>
      </Table.Td>
      {hasActionsColumn ? <Table.Td className="requests-table__actions">{actions}</Table.Td> : null}
    </Table.Tr>
  );
};
