import { Button, Group, Modal, Stack, Switch, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useCashCategoriesCreateMutation, useCashCategoriesUpdateMutation, type CashCategoryResponse } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

const NAME_MAX = 100;

export interface CashCategoryFormModalContainerProps {
  /** Catégorie à modifier ; absente pour une création. */
  category?: CashCategoryResponse;
  /** Appelée avec la catégorie enregistrée, avant la fermeture. */
  onSaved?: (saved: CashCategoryResponse) => void;
  onClose: () => void;
}

/** Ajout et modification d'une catégorie de dépense (avec `version`). « Avance ouvrier » (système) garde la personne obligatoire. */
export const CashCategoryFormModalContainer = ({ category, onSaved, onClose }: CashCategoryFormModalContainerProps) => {
  const { t } = useTranslation(["cash", "common", "errors"]);
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState<CashCategoryResponse | undefined>(category);
  const [nameFr, setNameFr] = useState(category?.nameFr ?? "");
  const [nameAr, setNameAr] = useState(category?.nameAr ?? "");
  const [requiresPerson, setRequiresPerson] = useState(category?.requiresPerson ?? false);
  const [requiresNote, setRequiresNote] = useState(category?.requiresNote ?? false);
  const [nameError, setNameError] = useState<string | undefined>(undefined);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [create, createState] = useCashCategoriesCreateMutation();
  const [update, updateState] = useCashCategoriesUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;
  const isSystem = edited?.systemCode != null;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    if (nameFr.trim() === "") {
      setNameError(t("cash:categories.nameRequired"));
      return;
    }
    setSubmitError(null);
    const body = { nameFr: nameFr.trim(), nameAr: nameAr.trim() === "" ? undefined : nameAr.trim(), requiresPerson, requiresNote };
    try {
      const saved = edited
        ? await update({ categoryId: edited.id, updateCashCategoryRequest: { version: edited.version, ...body } }).unwrap()
        : await create({ createCashCategoryRequest: body }).unwrap();
      showNotification({ type: "success", message: t(edited ? "cash:categories.updated" : "cash:categories.created") });
      onSaved?.(saved);
      onClose();
    } catch (error) {
      if (isApiError(error) && error.code === "CATEGORIE_EXISTANTE") setNameError(t("errors:CATEGORIE_EXISTANTE"));
      else setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t(edited ? "cash:categories.editTitle" : "cash:categories.createTitle")}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<CashCategoryResponse>
            error={submitError}
            generalTitle={t("cash:categories.generalError")}
            conflict={{
              title: t("cash:categories.generalError"),
              message: () => t("cash:categories.conflictMessage"),
              reloadLabel: t("common:actions.reload"),
              onReload: (current) => {
                setEdited(current);
                setNameFr(current.nameFr);
                setNameAr(current.nameAr ?? "");
                setRequiresPerson(current.requiresPerson);
                setRequiresNote(current.requiresNote);
                setSubmitError(null);
              },
            }}
          />
          <TextInput
            label={t("cash:categories.nameFr")}
            required
            maxLength={NAME_MAX}
            error={nameError}
            value={nameFr}
            onChange={(event) => {
              setNameFr(event.currentTarget.value);
              setNameError(undefined);
            }}
          />
          <TextInput label={t("cash:categories.nameAr")} dir="rtl" maxLength={NAME_MAX} value={nameAr} onChange={(event) => setNameAr(event.currentTarget.value)} />
          <Switch
            label={t("cash:categories.requiresPerson")}
            description={isSystem ? t("cash:categories.system") : undefined}
            disabled={isSystem}
            checked={requiresPerson}
            onChange={(event) => setRequiresPerson(event.currentTarget.checked)}
          />
          <Switch label={t("cash:categories.requiresNote")} checked={requiresNote} onChange={(event) => setRequiresNote(event.currentTarget.checked)} />
          <Group justify="flex-end">
            <Button variant="default" onClick={onClose} disabled={isSaving}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSaving}>
              {edited ? t("common:actions.save") : t("common:actions.create")}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
