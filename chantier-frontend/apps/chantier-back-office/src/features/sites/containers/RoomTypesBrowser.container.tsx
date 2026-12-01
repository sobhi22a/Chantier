import { Button, Group, Stack, Table } from "@mantine/core";
import { IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useRoomTypesActivateMutation,
  useRoomTypesDeactivateMutation,
  useRoomTypesDeleteMutation,
  useRoomTypesListQuery,
  type RoomTypeResponse,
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
import { RoomTypeFormModalContainer } from "./RoomTypeFormModal.container";

type Confirmation = { kind: "toggle" | "delete"; roomType: RoomTypeResponse };

/** Types de local : petite liste complète, désactivés compris. */
export const RoomTypesBrowserContainer = () => {
  const { t } = useTranslation(["sites", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [editing, setEditing] = useState<RoomTypeResponse | "new" | null>(null);
  const [confirmation, setConfirmation] = useState<Confirmation | null>(null);
  const [activate, activateState] = useRoomTypesActivateMutation();
  const [deactivate, deactivateState] = useRoomTypesDeactivateMutation();
  const [remove, removeState] = useRoomTypesDeleteMutation();
  const { data, isLoading, isError, error, refetch } = useRoomTypesListQuery({ includeInactive: true });
  const canUpdate = can(PERMISSIONS_RESOURCES.ROOM_TYPES, "Update");
  const canDelete = can(PERMISSIONS_RESOURCES.ROOM_TYPES, "Delete");
  const target = confirmation?.roomType;
  const deactivating = target?.isActive === true;

  const run = async (action: () => Promise<unknown>, successMessage: string) => {
    try {
      await action();
      showNotification({ type: "success", message: successMessage });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setConfirmation(null);
    }
  };

  const confirm = () => {
    if (!confirmation) return;
    const { roomType } = confirmation;
    const roomTypeId = roomType.id;
    if (confirmation.kind === "delete") {
      void run(() => remove({ roomTypeId }).unwrap(), t("sites:roomTypesAdmin.deleted"));
    } else if (roomType.isActive) {
      void run(() => deactivate({ roomTypeId }).unwrap(), t("sites:roomTypesAdmin.deactivated"));
    } else {
      void run(() => activate({ roomTypeId }).unwrap(), t("sites:roomTypesAdmin.activated"));
    }
  };

  const texts = () => {
    const name = target?.nameFr ?? "";
    if (confirmation?.kind === "delete") {
      return {
        title: t("sites:roomTypesAdmin.deleteTitle"),
        message: t("sites:roomTypesAdmin.deleteMessage", { name }),
        label: t("sites:roomTypesAdmin.deleteConfirm"),
      };
    }
    return {
      title: t(deactivating ? "sites:roomTypesAdmin.deactivateTitle" : "sites:roomTypesAdmin.activateTitle"),
      message: t(deactivating ? "sites:roomTypesAdmin.deactivateMessage" : "sites:roomTypesAdmin.activateMessage", { name }),
      label: t(deactivating ? "common:actions.deactivate" : "common:actions.activate"),
    };
  };
  const dialog = texts();

  return (
    <Stack gap="md">
      {can(PERMISSIONS_RESOURCES.ROOM_TYPES, "Create") ? (
        <Group justify="flex-end">
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("sites:roomTypesAdmin.create")}
          </Button>
        </Group>
      ) : null}

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.items.length === 0 ? <GenericEmptyComponent message={t("sites:roomTypesAdmin.empty")} /> : null}

      {data && data.items.length > 0 ? (
        <Table.ScrollContainer minWidth={560}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("sites:roomTypesAdmin.columns.nameFr")}</Table.Th>
                <Table.Th>{t("sites:roomTypesAdmin.columns.nameAr")}</Table.Th>
                <Table.Th>{t("sites:roomTypesAdmin.columns.state")}</Table.Th>
                {canUpdate || canDelete ? <Table.Th>{t("sites:roomTypesAdmin.columns.actions")}</Table.Th> : null}
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {data.items.map((roomType) => (
                <Table.Tr key={roomType.id}>
                  <Table.Td fw={700}>
                    <bdi>{roomType.nameFr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <bdi>{roomType.nameAr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <ActiveStateBadge isActive={roomType.isActive} />
                  </Table.Td>
                  {canUpdate || canDelete ? (
                    <Table.Td>
                      <Group gap="xs" wrap="nowrap">
                        {canUpdate ? (
                          <Button
                            variant="default"
                            size="compact-md"
                            aria-label={t("sites:roomTypesAdmin.edit", { name: roomType.nameFr })}
                            onClick={() => setEditing(roomType)}
                          >
                            {t("common:actions.edit")}
                          </Button>
                        ) : null}
                        {/* « Autre » porte le libellé libre : il reste toujours proposé. */}
                        {canUpdate && roomType.code !== "Other" ? (
                          <Button
                            variant="default"
                            size="compact-md"
                            aria-label={t(roomType.isActive ? "sites:roomTypesAdmin.deactivate" : "sites:roomTypesAdmin.activate", {
                              name: roomType.nameFr,
                            })}
                            onClick={() => setConfirmation({ kind: "toggle", roomType })}
                          >
                            {t(roomType.isActive ? "common:actions.deactivate" : "common:actions.activate")}
                          </Button>
                        ) : null}
                        {canDelete && !roomType.isSystem ? (
                          <Button
                            variant="subtle"
                            color="red"
                            size="compact-md"
                            aria-label={t("sites:roomTypesAdmin.delete", { name: roomType.nameFr })}
                            onClick={() => setConfirmation({ kind: "delete", roomType })}
                          >
                            {t("sites:roomTypesAdmin.deleteConfirm")}
                          </Button>
                        ) : null}
                      </Group>
                    </Table.Td>
                  ) : null}
                </Table.Tr>
              ))}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      ) : null}

      {editing ? (
        <RoomTypeFormModalContainer roomType={editing === "new" ? undefined : editing} onClose={() => setEditing(null)} />
      ) : null}

      <GenericConfirmDialogComponent
        opened={confirmation !== null}
        title={dialog.title}
        message={dialog.message}
        confirmLabel={dialog.label}
        danger={confirmation?.kind === "delete" || deactivating}
        loading={activateState.isLoading || deactivateState.isLoading || removeState.isLoading}
        onConfirm={confirm}
        onCancel={() => setConfirmation(null)}
      />
    </Stack>
  );
};
