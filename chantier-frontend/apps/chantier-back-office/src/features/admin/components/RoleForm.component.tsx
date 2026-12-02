import { Alert, Button, Checkbox, Fieldset, Group, SimpleGrid, Stack, Text, TextInput } from "@mantine/core";
import { IconInfoCircle } from "@tabler/icons-react";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, type PermissionResponse, type RoleResponse } from "@chantier-frontend/api-core";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

export interface RoleFormValues {
  name: string;
  description: string;
  permissions: string[];
}

export interface RoleFormProps {
  mode: "create" | "edit";
  initialValues: RoleFormValues;
  catalog: readonly PermissionResponse[];
  /** Consultation seule : rôle verrouillé ou droit de modification absent. */
  readOnly: boolean;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'enregistrement a réussi. */
  onSubmit: (values: RoleFormValues) => Promise<unknown>;
  onCancel: () => void;
  onConflictReload?: (current: RoleResponse) => void;
}

const NAME_PATTERN = /^[\p{L}\p{M}\p{Nd}][\p{L}\p{M}\p{Nd} '-]{1,49}$/u;

/** Description et droits d'un rôle, groupés par ressource. Les droits réservés à l'administrateur ne se cochent pas ailleurs. */
export const RoleForm = ({ mode, initialValues, catalog, readOnly, onSubmit, onCancel, onConflictReload }: RoleFormProps) => {
  const { t } = useTranslation(["team", "common"]);
  const [values, setValues] = useState(initialValues);
  const [nameError, setNameError] = useState(false);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [isSubmitting, setSubmitting] = useState(false);

  const groups = [...new Set(catalog.map((permission) => permission.resource))];
  const resourceLabel = (resource: string) => t(`team:permissions.resources.${resource as "Sites"}`, { defaultValue: resource });
  const actionLabel = (action: string) => t(`team:permissions.actions.${action as "View"}`, { defaultValue: action });

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (readOnly || isSubmitting) return;
    if (mode === "create" && !NAME_PATTERN.test(values.name.trim())) {
      setNameError(true);
      return;
    }
    setSubmitError(null);
    setSubmitting(true);
    const error = await onSubmit(values);
    setSubmitting(false);
    if (!error) return;
    if (isApiError(error) && error.code === "ROLE_EXISTANT") setNameError(true);
    setSubmitError(error);
  };

  const toggle = (code: string, checked: boolean) =>
    setValues((previous) => ({
      ...previous,
      permissions: checked ? [...previous.permissions, code] : previous.permissions.filter((candidate) => candidate !== code),
    }));

  return (
    <form onSubmit={(event) => void submit(event)} noValidate>
      <Stack gap="md">
        <FormSubmitAlerts<RoleResponse>
          error={submitError}
          generalTitle={t("team:roles.generalError")}
          conflict={{
            title: t("team:roles.conflictTitle"),
            message: (current) => t("team:roles.conflictMessage", { name: current.name }),
            reloadLabel: t("common:actions.reload"),
            onReload: (current) => {
              setValues({ name: current.name, description: current.description ?? "", permissions: [...current.permissions] });
              onConflictReload?.(current);
              setSubmitError(null);
            },
          }}
        />

        {mode === "create" ? (
          <TextInput
            label={t("team:roles.fields.name")}
            description={t("team:roles.fields.nameHelp")}
            required
            maxLength={50}
            error={nameError ? t("team:roles.nameRequired") : undefined}
            value={values.name}
            onChange={(event) => {
              const name = event.currentTarget.value;
              setNameError(false);
              setValues((previous) => ({ ...previous, name }));
            }}
          />
        ) : null}
        <TextInput
          label={t("team:roles.fields.description")}
          maxLength={200}
          disabled={readOnly}
          value={values.description}
          onChange={(event) => {
            const description = event.currentTarget.value;
            setValues((previous) => ({ ...previous, description }));
          }}
        />

        <Text fw={700}>{t("team:roles.fields.permissions")}</Text>
        <SimpleGrid cols={{ base: 1, sm: 2 }}>
          {groups.map((resource) => (
            <Fieldset key={resource} legend={resourceLabel(resource)}>
              <Stack gap="xs">
                {catalog
                  .filter((permission) => permission.resource === resource)
                  .map((permission) => {
                    const checked = values.permissions.includes(permission.code);
                    return (
                      <Checkbox
                        key={permission.code}
                        label={actionLabel(permission.action)}
                        description={
                          permission.reservedToAdmin
                            ? t("team:roles.reserved")
                            : permission.reservedToDirection
                              ? t("team:roles.reservedDirection")
                              : undefined
                        }
                        aria-label={`${resourceLabel(resource)} : ${actionLabel(permission.action)}`}
                        checked={checked}
                        disabled={readOnly || permission.reservedToAdmin || permission.reservedToDirection}
                        onChange={(event) => toggle(permission.code, event.currentTarget.checked)}
                      />
                    );
                  })}
              </Stack>
            </Fieldset>
          ))}
        </SimpleGrid>

        {readOnly ? (
          <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
            {t("team:roles.locked")}
          </Alert>
        ) : null}

        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
            {readOnly ? t("common:actions.close") : t("common:actions.cancel")}
          </Button>
          {readOnly ? null : (
            <Button type="submit" loading={isSubmitting}>
              {mode === "create" ? t("common:actions.create") : t("common:actions.save")}
            </Button>
          )}
        </Group>
      </Stack>
    </form>
  );
};
