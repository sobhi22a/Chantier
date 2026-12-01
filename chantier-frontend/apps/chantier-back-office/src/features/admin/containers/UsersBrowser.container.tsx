import { Button, Group, Select, Stack, TextInput } from "@mantine/core";
import { useDebouncedCallback } from "@mantine/hooks";
import { IconPlus, IconSearch } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useRolesListQuery,
  useUsersActivateMutation,
  useUsersDeactivateMutation,
  useUsersListQuery,
  useUsersResetPasswordMutation,
  type UserCredentialsResponse,
  type UserResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { PagedFooter } from "../../../shared/components/PagedFooter";
import { useRoleLabel } from "../../../shared/hooks/useRoleLabel";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { CredentialsModal } from "../components/CredentialsModal.component";
import { UsersTable } from "../components/UsersTable.component";
import { UserFormModalContainer } from "./UserFormModal.container";

export const USERS_PAGE_SIZE = 20;
const SEARCH_DEBOUNCE_MS = 300;

/** Comptes : recherche, rôle et état dans l'URL, pagination côté serveur (CA-004.8). */
export const UsersBrowserContainer = () => {
  const { t } = useTranslation(["team", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const roleLabel = useRoleLabel();
  const { params, update, page } = useUrlFilters();
  const [editing, setEditing] = useState<UserResponse | "new" | null>(null);
  const [toggling, setToggling] = useState<UserResponse | null>(null);
  const [resetting, setResetting] = useState<UserResponse | null>(null);
  // Le mot de passe provisoire ne reste que dans l'état de cet écran, le temps de le noter.
  const [credentials, setCredentials] = useState<UserCredentialsResponse | null>(null);
  const [activate, { isLoading: isActivating }] = useUsersActivateMutation();
  const [deactivate, { isLoading: isDeactivating }] = useUsersDeactivateMutation();
  const [resetPassword, resetState] = useUsersResetPasswordMutation();

  const q = params.get("q") ?? "";
  const role = params.get("role");
  const stateParam = params.get("state");
  const isActive = stateParam === "active" ? true : stateParam === "inactive" ? false : undefined;

  const [searchText, setSearchText] = useState(q);
  const updateSearch = useDebouncedCallback((value: string) => update({ q: value.trim() }), SEARCH_DEBOUNCE_MS);

  const { data, isLoading, isError, error, refetch } = useUsersListQuery({
    q: q || undefined,
    roleName: role ?? undefined,
    isActive,
    page,
    pageSize: USERS_PAGE_SIZE,
  });
  const { data: roles } = useRolesListQuery(undefined, { skip: !can(PERMISSIONS_RESOURCES.ROLES, "View") });
  const roleOptions = (roles?.items ?? []).map((item) => ({ value: item.name, label: roleLabel(item.name) }));

  const hasFilters = q !== "" || role !== null || isActive !== undefined;

  const confirmToggle = async () => {
    const user = toggling;
    if (!user) return;
    try {
      if (user.isActive) await deactivate({ userId: user.id }).unwrap();
      else await activate({ userId: user.id }).unwrap();
      showNotification({ type: "success", message: t(user.isActive ? "team:users.deactivated" : "team:users.activated") });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setToggling(null);
    }
  };

  const confirmReset = async () => {
    const user = resetting;
    if (!user) return;
    try {
      setCredentials(await resetPassword({ userId: user.id }).unwrap());
      // La réponse contient le mot de passe : on ne la garde pas dans le cache des requêtes.
      resetState.reset();
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setResetting(null);
    }
  };

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Group align="flex-end" wrap="wrap">
          <TextInput
            label={t("team:filters.search")}
            placeholder={t("team:users.searchPlaceholder")}
            leftSection={<IconSearch size={16} aria-hidden />}
            value={searchText}
            onChange={(event) => {
              setSearchText(event.currentTarget.value);
              updateSearch(event.currentTarget.value);
            }}
          />
          <Select
            label={t("team:filters.role")}
            placeholder={t("team:filters.allRoles")}
            clearable
            data={roleOptions}
            value={role}
            onChange={(value) => update({ role: value })}
          />
          <Select
            label={t("team:filters.state")}
            placeholder={t("team:filters.allStates")}
            clearable
            data={[
              { value: "active", label: t("team:state.active") },
              { value: "inactive", label: t("team:state.inactive") },
            ]}
            value={stateParam === "active" || stateParam === "inactive" ? stateParam : null}
            onChange={(value) => update({ state: value })}
          />
        </Group>
        {can(PERMISSIONS_RESOURCES.USERS, "Create") ? (
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("team:users.create")}
          </Button>
        ) : null}
      </Group>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}

      {data && data.items.length === 0 ? (
        <GenericEmptyComponent
          message={hasFilters ? t("team:users.noResults") : t("team:users.empty")}
          action={
            hasFilters ? (
              <Button
                variant="default"
                onClick={() => {
                  setSearchText("");
                  update({ q: null, role: null, state: null });
                }}
              >
                {t("team:filters.reset")}
              </Button>
            ) : undefined
          }
        />
      ) : null}

      {data && data.items.length > 0 ? (
        <>
          <UsersTable
            users={data.items}
            showPhone={can(PERMISSIONS_RESOURCES.USER_PHONE, "View")}
            canUpdate={can(PERMISSIONS_RESOURCES.USERS, "Update")}
            onEdit={setEditing}
            onToggle={setToggling}
            onReset={setResetting}
          />
          <PagedFooter
            totalCount={data.totalCount}
            pageSize={data.pageSize}
            page={page}
            onChange={(value) => update({ page: value > 1 ? String(value) : null })}
          />
        </>
      ) : null}

      {editing ? (
        <UserFormModalContainer
          user={editing === "new" ? undefined : editing}
          roles={roleOptions}
          onClose={() => setEditing(null)}
          onCreated={(created) => {
            setEditing(null);
            setCredentials(created);
          }}
        />
      ) : null}

      {credentials ? <CredentialsModal credentials={credentials} onClose={() => setCredentials(null)} /> : null}

      <GenericConfirmDialogComponent
        opened={toggling !== null}
        title={t(toggling?.isActive ? "team:users.deactivateTitle" : "team:users.activateTitle")}
        message={t(toggling?.isActive ? "team:users.deactivateMessage" : "team:users.activateMessage", { name: toggling?.fullName ?? "" })}
        confirmLabel={t(toggling?.isActive ? "common:actions.deactivate" : "common:actions.activate")}
        danger={toggling?.isActive === true}
        loading={isActivating || isDeactivating}
        onConfirm={() => void confirmToggle()}
        onCancel={() => setToggling(null)}
      />
      <GenericConfirmDialogComponent
        opened={resetting !== null}
        danger
        title={t("team:users.resetTitle")}
        message={t("team:users.resetMessage", { name: resetting?.fullName ?? "" })}
        confirmLabel={t("common:actions.confirm")}
        loading={resetState.isLoading}
        onConfirm={() => void confirmReset()}
        onCancel={() => setResetting(null)}
      />
    </Stack>
  );
};
