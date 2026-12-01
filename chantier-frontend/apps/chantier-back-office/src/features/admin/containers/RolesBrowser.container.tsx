import { Badge, Button, Group, Stack, Table, Text } from "@mantine/core";
import { IconLock, IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useRolesListQuery, type RoleResponse } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { useRoleLabel } from "../../../shared/hooks/useRoleLabel";
import { RoleFormModalContainer } from "./RoleFormModal.container";

/** Rôles : nombre de comptes et de droits ; un rôle fixe est signalé, l'administrateur est verrouillé. */
export const RolesBrowserContainer = () => {
  const { t } = useTranslation(["team", "common"]);
  const { can } = usePermissions();
  const { describe } = useApiErrorMessage();
  const roleLabel = useRoleLabel();
  const [editing, setEditing] = useState<RoleResponse | "new" | null>(null);
  const { data, isLoading, isError, error, refetch } = useRolesListQuery();
  const canUpdate = can(PERMISSIONS_RESOURCES.ROLES, "Update");

  return (
    <Stack gap="md">
      {can(PERMISSIONS_RESOURCES.ROLES, "Create") ? (
        <Group justify="flex-end">
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("team:roles.create")}
          </Button>
        </Group>
      ) : null}

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}

      {data ? (
        <Table.ScrollContainer minWidth={720}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("team:roles.columns.name")}</Table.Th>
                <Table.Th>{t("team:roles.columns.description")}</Table.Th>
                <Table.Th>{t("team:roles.columns.users")}</Table.Th>
                <Table.Th>{t("team:roles.columns.permissions")}</Table.Th>
                <Table.Th>{t("team:roles.columns.actions")}</Table.Th>
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {data.items.map((role) => {
                const name = roleLabel(role.name);
                const editable = canUpdate && !role.isLocked;
                return (
                  <Table.Tr key={role.id}>
                    <Table.Td>
                      <Group gap="xs">
                        <Text fw={700}>
                          <bdi>{name}</bdi>
                        </Text>
                        {role.isSystem ? (
                          <Badge variant="light" color="gray" leftSection={role.isLocked ? <IconLock size={12} aria-hidden /> : undefined}>
                            {t("team:roles.system")}
                          </Badge>
                        ) : null}
                      </Group>
                    </Table.Td>
                    <Table.Td>
                      <bdi>{role.description}</bdi>
                    </Table.Td>
                    <Table.Td>{role.userCount}</Table.Td>
                    <Table.Td>{role.permissions.length}</Table.Td>
                    <Table.Td>
                      <Button
                        variant="default"
                        size="compact-md"
                        aria-label={t(editable ? "team:roles.edit" : "team:roles.view", { name })}
                        onClick={() => setEditing(role)}
                      >
                        {t(editable ? "team:roles.editAction" : "team:roles.viewAction")}
                      </Button>
                    </Table.Td>
                  </Table.Tr>
                );
              })}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      ) : null}

      {editing ? <RoleFormModalContainer role={editing === "new" ? undefined : editing} onClose={() => setEditing(null)} /> : null}
    </Stack>
  );
};
