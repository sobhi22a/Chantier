import { Button, Group, Stack, Table, Title } from "@mantine/core";
import { IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useRequestStatusesActivateMutation,
  useRequestStatusesDeactivateMutation,
  useRequestStatusesDeleteMutation,
  useRequestStatusesGetQuery,
  type RequestStatus,
  type RequestSubStatusResponse,
} from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { RequestStatusBadge, SubStatusBadge } from "../../materials/components/RequestBadges.component";
import { useRequestStatusDisplay } from "../../materials/containers/useRequestStatusDisplay";
import { REQUEST_STATUSES } from "../../materials/types/requestTypes";
import { ActiveStateBadge } from "../components/ActiveStateBadge.component";
import { SubStatusFormModalContainer } from "./SubStatusFormModal.container";
import { SystemStatusFormModalContainer } from "./SystemStatusFormModal.container";

/** Les 8 statuts système (libellé et couleur modifiables) puis les sous-statuts libres. */
export const RequestStatusesBrowserContainer = () => {
  const { t } = useTranslation(["materials", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const display = useRequestStatusDisplay();
  const [system, setSystem] = useState<RequestStatus | null>(null);
  const [editing, setEditing] = useState<RequestSubStatusResponse | "new" | null>(null);
  const [deleting, setDeleting] = useState<RequestSubStatusResponse | null>(null);
  const [activate] = useRequestStatusesActivateMutation();
  const [deactivate] = useRequestStatusesDeactivateMutation();
  const [remove, removeState] = useRequestStatusesDeleteMutation();
  const { data, isLoading, isError, error, refetch } = useRequestStatusesGetQuery({ includeInactive: true });
  const canUpdate = can("RequestStatuses.Update");
  const canDelete = can("RequestStatuses.Delete");

  const run = async (action: () => Promise<unknown>, successMessage: string) => {
    try {
      await action();
      showNotification({ type: "success", message: successMessage });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setDeleting(null);
    }
  };

  const toggle = (subStatus: RequestSubStatusResponse) => {
    const subStatusId = subStatus.id;
    void run(
      () => (subStatus.isActive ? deactivate({ subStatusId }) : activate({ subStatusId })).unwrap(),
      t("materials:statusAdmin.saved"),
    );
  };

  if (isLoading) return <GenericLoaderComponent />;
  if (isError || !data) return <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} />;

  return (
    <Stack gap="md">
      <Title order={2} size="h3">
        {t("materials:statusAdmin.system")}
      </Title>
      <Table.ScrollContainer minWidth={480}>
        <Table>
          <Table.Tbody>
            {REQUEST_STATUSES.map((status) => (
              <Table.Tr key={status}>
                <Table.Td fw={700}>{t(`materials:status.${status}`)}</Table.Td>
                <Table.Td>
                  <RequestStatusBadge status={status} />
                </Table.Td>
                <Table.Td ta="end">
                  {canUpdate ? (
                    <Button
                      variant="default"
                      size="compact-md"
                      aria-label={t("materials:statusAdmin.edit", { name: t(`materials:status.${status}`) })}
                      onClick={() => setSystem(status)}
                    >
                      {t("common:actions.edit")}
                    </Button>
                  ) : null}
                </Table.Td>
              </Table.Tr>
            ))}
          </Table.Tbody>
        </Table>
      </Table.ScrollContainer>

      <Group justify="space-between">
        <Title order={2} size="h3">
          {t("materials:statusAdmin.subStatuses")}
        </Title>
        {can("RequestStatuses.Create") ? (
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("materials:statusAdmin.create")}
          </Button>
        ) : null}
      </Group>

      {data.subStatuses.length === 0 ? <GenericEmptyComponent message={t("materials:statusAdmin.empty")} /> : null}
      {data.subStatuses.length > 0 ? (
        <Table.ScrollContainer minWidth={640}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("materials:statusAdmin.parent")}</Table.Th>
                <Table.Th>{t("materials:statusAdmin.name")}</Table.Th>
                <Table.Th>{t("materials:statusAdmin.state")}</Table.Th>
                <Table.Th>{t("materials:detail.actions")}</Table.Th>
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {data.subStatuses.map((subStatus) => (
                <Table.Tr key={subStatus.id}>
                  <Table.Td>{display.label(subStatus.parentStatus)}</Table.Td>
                  <Table.Td>
                    <SubStatusBadge subStatus={{ ...subStatus, nameAr: subStatus.nameAr ?? null }} />
                  </Table.Td>
                  <Table.Td>
                    <ActiveStateBadge isActive={subStatus.isActive} />
                  </Table.Td>
                  <Table.Td>
                    <Group gap="xs" wrap="nowrap">
                      {canUpdate ? (
                        <>
                          <Button
                            variant="default"
                            size="compact-md"
                            aria-label={t("materials:statusAdmin.edit", { name: subStatus.nameFr })}
                            onClick={() => setEditing(subStatus)}
                          >
                            {t("common:actions.edit")}
                          </Button>
                          <Button
                            variant="default"
                            size="compact-md"
                            aria-label={t(subStatus.isActive ? "materials:statusAdmin.deactivate" : "materials:statusAdmin.activate", {
                              name: subStatus.nameFr,
                            })}
                            onClick={() => toggle(subStatus)}
                          >
                            {t(subStatus.isActive ? "common:actions.deactivate" : "common:actions.activate")}
                          </Button>
                        </>
                      ) : null}
                      {canDelete ? (
                        <Button
                          variant="subtle"
                          color="red"
                          size="compact-md"
                          aria-label={t("materials:statusAdmin.delete", { name: subStatus.nameFr })}
                          onClick={() => setDeleting(subStatus)}
                        >
                          {t("materials:statusAdmin.deleteConfirm")}
                        </Button>
                      ) : null}
                    </Group>
                  </Table.Td>
                </Table.Tr>
              ))}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      ) : null}

      {system ? (
        <SystemStatusFormModalContainer
          status={system}
          setting={data.statuses.find((setting) => setting.status === system)}
          onClose={() => setSystem(null)}
        />
      ) : null}
      {editing ? <SubStatusFormModalContainer subStatus={editing === "new" ? undefined : editing} onClose={() => setEditing(null)} /> : null}

      <GenericConfirmDialogComponent
        opened={deleting !== null}
        title={t("materials:statusAdmin.deleteTitle")}
        message={t("materials:statusAdmin.deleteMessage", { name: deleting?.nameFr ?? "" })}
        confirmLabel={t("materials:statusAdmin.deleteConfirm")}
        danger
        loading={removeState.isLoading}
        onConfirm={() => {
          if (deleting) void run(() => remove({ subStatusId: deleting.id }).unwrap(), t("materials:statusAdmin.deleted"));
        }}
        onCancel={() => setDeleting(null)}
      />
    </Stack>
  );
};
