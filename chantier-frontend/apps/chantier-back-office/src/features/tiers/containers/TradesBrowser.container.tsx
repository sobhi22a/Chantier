import { Button, Group, Stack, Table } from "@mantine/core";
import { IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useTradesActivateMutation,
  useTradesDeactivateMutation,
  useTradesListQuery,
  type TradeResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { ActiveStateBadge } from "../../catalog/components/ActiveStateBadge.component";
import { TradeFormModalContainer } from "./TradeFormModal.container";

/** Métiers : petite liste complète, désactivés compris. */
export const TradesBrowserContainer = () => {
  const { t } = useTranslation(["team", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [editing, setEditing] = useState<TradeResponse | "new" | null>(null);
  const [toggling, setToggling] = useState<TradeResponse | null>(null);
  const [activate, { isLoading: isActivating }] = useTradesActivateMutation();
  const [deactivate, { isLoading: isDeactivating }] = useTradesDeactivateMutation();
  const { data, isLoading, isError, error, refetch } = useTradesListQuery({ includeInactive: true });
  const canUpdate = can(PERMISSIONS_RESOURCES.TRADES, "Update");

  const confirmToggle = async () => {
    const trade = toggling;
    if (!trade) return;
    try {
      if (trade.isActive) await deactivate({ tradeId: trade.id }).unwrap();
      else await activate({ tradeId: trade.id }).unwrap();
      showNotification({ type: "success", message: t(trade.isActive ? "team:trades.deactivated" : "team:trades.activated") });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setToggling(null);
    }
  };

  return (
    <Stack gap="md">
      {can(PERMISSIONS_RESOURCES.TRADES, "Create") ? (
        <Group justify="flex-end">
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("team:trades.create")}
          </Button>
        </Group>
      ) : null}

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.items.length === 0 ? <GenericEmptyComponent message={t("team:trades.empty")} /> : null}

      {data && data.items.length > 0 ? (
        <Table.ScrollContainer minWidth={560}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("team:trades.columns.nameFr")}</Table.Th>
                <Table.Th>{t("team:trades.columns.nameAr")}</Table.Th>
                <Table.Th>{t("team:trades.columns.state")}</Table.Th>
                {canUpdate ? <Table.Th>{t("team:trades.columns.actions")}</Table.Th> : null}
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {data.items.map((trade) => (
                <Table.Tr key={trade.id}>
                  <Table.Td fw={700}>
                    <bdi>{trade.nameFr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <bdi>{trade.nameAr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <ActiveStateBadge isActive={trade.isActive} />
                  </Table.Td>
                  {canUpdate ? (
                    <Table.Td>
                      <Group gap="xs" wrap="nowrap">
                        <Button variant="default" size="compact-md" aria-label={t("team:trades.edit", { name: trade.nameFr })} onClick={() => setEditing(trade)}>
                          {t("common:actions.edit")}
                        </Button>
                        <Button
                          variant="default"
                          size="compact-md"
                          aria-label={t(trade.isActive ? "team:trades.deactivate" : "team:trades.activate", { name: trade.nameFr })}
                          onClick={() => setToggling(trade)}
                        >
                          {t(trade.isActive ? "common:actions.deactivate" : "common:actions.activate")}
                        </Button>
                      </Group>
                    </Table.Td>
                  ) : null}
                </Table.Tr>
              ))}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      ) : null}

      {editing ? <TradeFormModalContainer trade={editing === "new" ? undefined : editing} onClose={() => setEditing(null)} /> : null}

      <GenericConfirmDialogComponent
        opened={toggling !== null}
        title={t(toggling?.isActive ? "team:trades.deactivateTitle" : "team:trades.activateTitle")}
        message={t(toggling?.isActive ? "team:trades.deactivateMessage" : "team:trades.activateMessage", { name: toggling?.nameFr ?? "" })}
        confirmLabel={t(toggling?.isActive ? "common:actions.deactivate" : "common:actions.activate")}
        danger={toggling?.isActive === true}
        loading={isActivating || isDeactivating}
        onConfirm={() => void confirmToggle()}
        onCancel={() => setToggling(null)}
      />
    </Stack>
  );
};
