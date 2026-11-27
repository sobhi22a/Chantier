import { Badge, Button, Group, Table, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";

import type { UserResponse } from "@chantier-frontend/api-core";
import { Ltr } from "@chantier-frontend/i18n";

import { useRoleLabel } from "../../../shared/hooks/useRoleLabel";
import { ActiveStateBadge } from "../../catalog/components/ActiveStateBadge.component";

export interface UsersTableProps {
  users: readonly UserResponse[];
  /** Colonne téléphone : seulement avec `UserPhone.View` (le serveur n'envoie pas le numéro sinon). */
  showPhone: boolean;
  canUpdate: boolean;
  onEdit: (user: UserResponse) => void;
  onToggle: (user: UserResponse) => void;
  onReset: (user: UserResponse) => void;
}

/** Comptes : nom, identifiant, rôle, état. */
export const UsersTable = ({ users, showPhone, canUpdate, onEdit, onToggle, onReset }: UsersTableProps) => {
  const { t } = useTranslation(["team", "common"]);
  const roleLabel = useRoleLabel();

  return (
    <Table.ScrollContainer minWidth={820}>
      <Table>
        <Table.Thead>
          <Table.Tr>
            <Table.Th>{t("team:users.columns.fullName")}</Table.Th>
            <Table.Th>{t("team:users.columns.userName")}</Table.Th>
            <Table.Th>{t("team:users.columns.role")}</Table.Th>
            {showPhone ? <Table.Th>{t("team:users.columns.phone")}</Table.Th> : null}
            <Table.Th>{t("team:users.columns.state")}</Table.Th>
            {canUpdate ? <Table.Th>{t("team:users.columns.actions")}</Table.Th> : null}
          </Table.Tr>
        </Table.Thead>
        <Table.Tbody>
          {users.map((user) => (
            <Table.Tr key={user.id}>
              <Table.Td fw={700}>
                <bdi>{user.fullName}</bdi>
              </Table.Td>
              <Table.Td>
                <Ltr>{user.userName}</Ltr>
              </Table.Td>
              <Table.Td>
                <Text size="sm">{roleLabel(user.role)}</Text>
              </Table.Td>
              {showPhone ? <Table.Td>{user.phone ? <Ltr>{user.phone}</Ltr> : t("team:users.noPhone")}</Table.Td> : null}
              <Table.Td>
                <Group gap="xs">
                  <ActiveStateBadge isActive={user.isActive} />
                  {user.isActive && user.mustChangePassword ? (
                    <Badge color="orange" variant="light" size="lg">
                      {t("team:users.provisional")}
                    </Badge>
                  ) : null}
                </Group>
              </Table.Td>
              {canUpdate ? (
                <Table.Td>
                  <Group gap="xs" wrap="nowrap">
                    <Button variant="default" size="compact-md" aria-label={t("team:users.edit", { name: user.fullName })} onClick={() => onEdit(user)}>
                      {t("common:actions.edit")}
                    </Button>
                    <Button variant="default" size="compact-md" aria-label={t("team:users.resetLabel", { name: user.fullName })} onClick={() => onReset(user)}>
                      {t("team:users.reset")}
                    </Button>
                    <Button
                      variant="default"
                      size="compact-md"
                      aria-label={t(user.isActive ? "team:users.deactivate" : "team:users.activate", { name: user.fullName })}
                      onClick={() => onToggle(user)}
                    >
                      {t(user.isActive ? "common:actions.deactivate" : "common:actions.activate")}
                    </Button>
                  </Group>
                </Table.Td>
              ) : null}
            </Table.Tr>
          ))}
        </Table.Tbody>
      </Table>
    </Table.ScrollContainer>
  );
};
