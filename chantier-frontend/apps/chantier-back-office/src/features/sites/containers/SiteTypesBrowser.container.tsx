import { Button, Group, Stack, Table } from "@mantine/core";
import { IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useSiteTypesActivateMutation,
  useSiteTypesDeactivateMutation,
  useSiteTypesDeleteMutation,
  useSiteTypesListQuery,
  type SiteTypeResponse,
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
import { SiteTypeFormModalContainer } from "./SiteTypeFormModal.container";

type Confirmation = { kind: "toggle" | "delete"; siteType: SiteTypeResponse };

/** Types d'ouvrage : petite liste complète, désactivés compris. */
export const SiteTypesBrowserContainer = () => {
  const { t } = useTranslation(["sites", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [editing, setEditing] = useState<SiteTypeResponse | "new" | null>(null);
  const [confirmation, setConfirmation] = useState<Confirmation | null>(null);
  const [activate, activateState] = useSiteTypesActivateMutation();
  const [deactivate, deactivateState] = useSiteTypesDeactivateMutation();
  const [remove, removeState] = useSiteTypesDeleteMutation();
  const { data, isLoading, isError, error, refetch } = useSiteTypesListQuery({ includeInactive: true });
  const canUpdate = can(PERMISSIONS_RESOURCES.SITE_TYPES, "Update");
  const canDelete = can(PERMISSIONS_RESOURCES.SITE_TYPES, "Delete");
  const target = confirmation?.siteType;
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
    const { siteType } = confirmation;
    const siteTypeId = siteType.id;
    if (confirmation.kind === "delete") {
      void run(() => remove({ siteTypeId }).unwrap(), t("sites:siteTypesAdmin.deleted"));
    } else if (siteType.isActive) {
      void run(() => deactivate({ siteTypeId }).unwrap(), t("sites:siteTypesAdmin.deactivated"));
    } else {
      void run(() => activate({ siteTypeId }).unwrap(), t("sites:siteTypesAdmin.activated"));
    }
  };

  const texts = () => {
    const name = target?.nameFr ?? "";
    if (confirmation?.kind === "delete") {
      return {
        title: t("sites:siteTypesAdmin.deleteTitle"),
        message: t("sites:siteTypesAdmin.deleteMessage", { name }),
        label: t("sites:siteTypesAdmin.deleteConfirm"),
      };
    }
    return {
      title: t(deactivating ? "sites:siteTypesAdmin.deactivateTitle" : "sites:siteTypesAdmin.activateTitle"),
      message: t(deactivating ? "sites:siteTypesAdmin.deactivateMessage" : "sites:siteTypesAdmin.activateMessage", { name }),
      label: t(deactivating ? "common:actions.deactivate" : "common:actions.activate"),
    };
  };
  const dialog = texts();

  return (
    <Stack gap="md">
      {can(PERMISSIONS_RESOURCES.SITE_TYPES, "Create") ? (
        <Group justify="flex-end">
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("sites:siteTypesAdmin.create")}
          </Button>
        </Group>
      ) : null}

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.items.length === 0 ? <GenericEmptyComponent message={t("sites:siteTypesAdmin.empty")} /> : null}

      {data && data.items.length > 0 ? (
        <Table.ScrollContainer minWidth={560}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("sites:siteTypesAdmin.columns.nameFr")}</Table.Th>
                <Table.Th>{t("sites:siteTypesAdmin.columns.nameAr")}</Table.Th>
                <Table.Th>{t("sites:siteTypesAdmin.columns.state")}</Table.Th>
                {canUpdate || canDelete ? <Table.Th>{t("sites:siteTypesAdmin.columns.actions")}</Table.Th> : null}
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {data.items.map((siteType) => (
                <Table.Tr key={siteType.id}>
                  <Table.Td fw={700}>
                    <bdi>{siteType.nameFr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <bdi>{siteType.nameAr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <ActiveStateBadge isActive={siteType.isActive} />
                  </Table.Td>
                  {canUpdate || canDelete ? (
                    <Table.Td>
                      <Group gap="xs" wrap="nowrap">
                        {canUpdate ? (
                          <Button
                            variant="default"
                            size="compact-md"
                            aria-label={t("sites:siteTypesAdmin.edit", { name: siteType.nameFr })}
                            onClick={() => setEditing(siteType)}
                          >
                            {t("common:actions.edit")}
                          </Button>
                        ) : null}
                        {/* « Autre » porte le libellé libre : il reste toujours proposé. */}
                        {canUpdate && siteType.code !== "Other" ? (
                          <Button
                            variant="default"
                            size="compact-md"
                            aria-label={t(siteType.isActive ? "sites:siteTypesAdmin.deactivate" : "sites:siteTypesAdmin.activate", {
                              name: siteType.nameFr,
                            })}
                            onClick={() => setConfirmation({ kind: "toggle", siteType })}
                          >
                            {t(siteType.isActive ? "common:actions.deactivate" : "common:actions.activate")}
                          </Button>
                        ) : null}
                        {canDelete && !siteType.isSystem ? (
                          <Button
                            variant="subtle"
                            color="red"
                            size="compact-md"
                            aria-label={t("sites:siteTypesAdmin.delete", { name: siteType.nameFr })}
                            onClick={() => setConfirmation({ kind: "delete", siteType })}
                          >
                            {t("sites:siteTypesAdmin.deleteConfirm")}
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
        <SiteTypeFormModalContainer siteType={editing === "new" ? undefined : editing} onClose={() => setEditing(null)} />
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
