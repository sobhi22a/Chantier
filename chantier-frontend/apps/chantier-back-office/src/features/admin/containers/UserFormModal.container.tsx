import { Modal } from "@mantine/core";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useUsersCreateMutation,
  useUsersUpdateMutation,
  type UserCredentialsResponse,
  type UserResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { useNotifications } from "@chantier-frontend/user-interface";

import { UserForm } from "../components/UserForm.component";
import {
  emptyUserFormValues,
  toCreateUserRequest,
  toUpdateUserRequest,
  userToFormValues,
  type UserFormValues,
} from "../types/userForm.zod";

export interface UserFormModalContainerProps {
  /** Compte à modifier ; absent pour une création. */
  user?: UserResponse;
  roles: ReadonlyArray<{ value: string; label: string }>;
  onClose: () => void;
  onCreated: (credentials: UserCredentialsResponse) => void;
}

/** Création (le mot de passe provisoire est ensuite affiché) et modification d'un compte (avec `version`). */
export const UserFormModalContainer = ({ user, roles, onClose, onCreated }: UserFormModalContainerProps) => {
  const { t } = useTranslation("team");
  const { can } = usePermissions();
  const { showNotification } = useNotifications();
  const [editedUser, setEditedUser] = useState<UserResponse | undefined>(user);
  const [createUser] = useUsersCreateMutation();
  const [updateUser] = useUsersUpdateMutation();
  const canEditPhone = can(PERMISSIONS_RESOURCES.USER_PHONE, "View");

  const handleSubmit = async (values: UserFormValues): Promise<unknown> => {
    try {
      if (editedUser) {
        await updateUser({ userId: editedUser.id, updateUserRequest: toUpdateUserRequest(values, editedUser.version, canEditPhone) }).unwrap();
        showNotification({ type: "success", message: t("users.updated") });
        onClose();
      } else {
        const credentials = await createUser({ createUserRequest: toCreateUserRequest(values, canEditPhone) }).unwrap();
        showNotification({ type: "success", message: t("users.created") });
        onCreated(credentials);
      }
      return undefined;
    } catch (error) {
      return error;
    }
  };

  return (
    <Modal opened onClose={onClose} title={editedUser ? t("users.editTitle") : t("users.createTitle")}>
      <UserForm
        key={editedUser?.version ?? "new"}
        mode={editedUser ? "edit" : "create"}
        initialValues={editedUser ? userToFormValues(editedUser) : emptyUserFormValues()}
        roles={roles}
        canEditPhone={canEditPhone}
        onSubmit={handleSubmit}
        onCancel={onClose}
        onConflictReload={setEditedUser}
      />
    </Modal>
  );
};
