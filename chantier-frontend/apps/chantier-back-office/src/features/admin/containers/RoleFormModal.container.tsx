import { Modal } from "@mantine/core";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useRolesCreateMutation,
  useRolesPermissionsQuery,
  useRolesUpdateMutation,
  type RoleResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { useRoleLabel } from "../../../shared/hooks/useRoleLabel";
import { RoleForm, type RoleFormValues } from "../components/RoleForm.component";

export interface RoleFormModalContainerProps {
  /** Rôle à modifier ou consulter ; absent pour une création. */
  role?: RoleResponse;
  onClose: () => void;
}

/** Création d'un rôle et modification de ses droits (avec `version`). */
export const RoleFormModalContainer = ({ role, onClose }: RoleFormModalContainerProps) => {
  const { t } = useTranslation("team");
  const { can } = usePermissions();
  const { showNotification } = useNotifications();
  const roleLabel = useRoleLabel();
  const [editedRole, setEditedRole] = useState<RoleResponse | undefined>(role);
  const [createRole] = useRolesCreateMutation();
  const [updateRole] = useRolesUpdateMutation();
  const { data: catalog } = useRolesPermissionsQuery();
  const readOnly = editedRole ? editedRole.isLocked || !can(PERMISSIONS_RESOURCES.ROLES, "Update") : false;

  const handleSubmit = async (values: RoleFormValues): Promise<unknown> => {
    const description = values.description.trim() === "" ? null : values.description.trim();
    try {
      if (editedRole) {
        await updateRole({
          roleId: editedRole.id,
          updateRoleRequest: { version: editedRole.version, description, permissions: values.permissions },
        }).unwrap();
      } else {
        await createRole({ createRoleRequest: { name: values.name.trim(), description, permissions: values.permissions } }).unwrap();
      }
      showNotification({ type: "success", message: editedRole ? t("roles.updated") : t("roles.created") });
      onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  return (
    <Modal
      opened
      size="xl"
      onClose={onClose}
      title={editedRole ? t("roles.editTitle", { name: roleLabel(editedRole.name) }) : t("roles.createTitle")}
    >
      {catalog ? (
        <RoleForm
          key={editedRole?.version ?? "new"}
          mode={editedRole ? "edit" : "create"}
          initialValues={{
            name: editedRole?.name ?? "",
            description: editedRole?.description ?? "",
            permissions: [...(editedRole?.permissions ?? [])],
          }}
          catalog={catalog.items}
          readOnly={readOnly}
          onSubmit={handleSubmit}
          onCancel={onClose}
          onConflictReload={setEditedRole}
        />
      ) : (
        <GenericLoaderComponent />
      )}
    </Modal>
  );
};
