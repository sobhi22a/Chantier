import { zodResolver } from "@hookform/resolvers/zod";
import { Button, Group, Select, Stack, TextInput } from "@mantine/core";
import { useState } from "react";
import { Controller, useForm } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { isApiError, type UserResponse } from "@chantier-frontend/api-core";
import { applyServerErrors, useFieldError, type CodeToField } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { createUserSchema, updateUserSchema, userToFormValues, type UserFormValues } from "../types/userForm.zod";

export interface UserFormProps {
  mode: "create" | "edit";
  initialValues: UserFormValues;
  roles: ReadonlyArray<{ value: string; label: string }>;
  /** Le téléphone n'existe dans le formulaire que pour un rôle qui le voit (`UserPhone.View`). */
  canEditPhone: boolean;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'enregistrement a réussi. */
  onSubmit: (values: UserFormValues) => Promise<unknown>;
  onCancel: () => void;
  onConflictReload?: (current: UserResponse) => void;
}

const CODE_TO_FIELD: CodeToField<UserFormValues> = { IDENTIFIANT_EXISTANT: "userName", DERNIER_ADMINISTRATEUR: "roleName" };

/** Formulaire d'un compte : aucun mot de passe, le serveur en génère un provisoire. */
export const UserForm = ({ mode, initialValues, roles, canEditPhone, onSubmit, onCancel, onConflictReload }: UserFormProps) => {
  const { t } = useTranslation(["team", "common"]);
  const fieldError = useFieldError();
  const [submitError, setSubmitError] = useState<unknown>(null);

  const {
    register,
    control,
    handleSubmit,
    setError,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<UserFormValues>({
    resolver: zodResolver(mode === "create" ? createUserSchema : updateUserSchema),
    defaultValues: initialValues,
  });

  const submit = async (values: UserFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(values);
    if (!error) return;
    const isConflict = isApiError(error) && error.code === "CONFLIT_VERSION";
    if (isConflict || !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  return (
    <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
      <Stack gap="md">
        <FormSubmitAlerts<UserResponse>
          error={submitError}
          generalTitle={t("team:users.generalError")}
          conflict={{
            title: t("team:users.conflictTitle"),
            message: (current) => t("team:users.conflictMessage", { name: current.updatedByName ?? "—" }),
            reloadLabel: t("common:actions.reload"),
            onReload: (current) => {
              reset(userToFormValues(current));
              onConflictReload?.(current);
              setSubmitError(null);
            },
          }}
        />

        <TextInput label={t("team:users.fields.fullName")} required error={fieldError(errors.fullName)} {...register("fullName")} />
        <TextInput
          label={t("team:users.fields.userName")}
          description={mode === "create" ? t("team:users.fields.userNameHelp") : undefined}
          required
          disabled={mode === "edit"}
          dir="ltr"
          autoComplete="off"
          error={fieldError(errors.userName)}
          {...register("userName")}
        />
        <Controller
          control={control}
          name="roleName"
          render={({ field }) => (
            <Select
              label={t("team:users.fields.role")}
              placeholder={t("team:users.fields.rolePlaceholder")}
              required
              data={[...roles]}
              value={field.value === "" ? null : field.value}
              onChange={(value) => field.onChange(value ?? "")}
              error={fieldError(errors.roleName)}
            />
          )}
        />
        <Controller
          control={control}
          name="language"
          render={({ field }) => (
            <Select
              label={t("team:users.fields.language")}
              required
              allowDeselect={false}
              data={[
                { value: "fr", label: t("common:language.fr") },
                { value: "ar", label: t("common:language.ar") },
              ]}
              value={field.value}
              onChange={(value) => field.onChange(value ?? "fr")}
            />
          )}
        />
        {canEditPhone ? (
          <TextInput
            label={t("team:users.fields.phone")}
            description={t("team:users.fields.phoneHelp")}
            inputMode="tel"
            dir="ltr"
            error={fieldError(errors.phone)}
            {...register("phone")}
          />
        ) : null}

        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
            {t("common:actions.cancel")}
          </Button>
          <Button type="submit" loading={isSubmitting}>
            {mode === "create" ? t("common:actions.create") : t("common:actions.save")}
          </Button>
        </Group>
      </Stack>
    </form>
  );
};
