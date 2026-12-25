import { Alert, Button, Center, Group, Loader, Modal, Stack, Text } from "@mantine/core";
import { IconAlertTriangle, IconCircleCheck } from "@tabler/icons-react";
import { useRef, useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useCashCategoriesListQuery,
  useCashExpensesCreateMutation,
  useCashExpensesUpdateMutation,
  useCashSettingsGetQuery,
  type CashBoxResponse,
  type CashExpenseDetailResponse,
  type CashExpenseResponse,
} from "@chantier-frontend/api-core";
import { Ltr } from "@chantier-frontend/i18n";
import { GenericErrorComponent, useNotifications } from "@chantier-frontend/user-interface";

import { usePermissions } from "@chantier-frontend/authentication";

import { ExpenseForm } from "../components/ExpenseForm.component";
import {
  emptyExpenseFormValues,
  expenseToFormValues,
  toCreateExpenseRequest,
  toUpdateExpenseRequest,
  type ExpenseFormValues,
} from "../types/cashForms.zod";
import { DEFAULT_MAX_PHOTO_BYTES } from "../types/cashTypes";
import { CashCategoriesModalContainer } from "./CashCategoriesModal.container";
import { CashCategoryFormModalContainer } from "./CashCategoryFormModal.container";
import { useCashPhotoUpload } from "./useCashPhotoUpload";

export interface ExpenseFormModalContainerProps {
  box: CashBoxResponse;
  /** Dépense corrigée ; absente pour une saisie. */
  expense?: CashExpenseResponse;
  /** Saisie : catégorie de départ (le bouton « Avance ouvrier » choisit « Avance ouvrier », CA-CAI-005.1). */
  presetCategoryCode?: string;
  onClose: () => void;
}

/**
 * Saisie (numéro `DEC-nnn` donné par le serveur) et correction d'une dépense avec `version`. Le `clientId` est posé à l'ouverture :
 * un double appui renvoie la même dépense, donc un seul numéro (CA-CAI-003.8). Envoi en trois temps (RQ-06) : la dépense (`withPhoto`),
 * puis les métadonnées de la photo, puis le fichier. Si le fichier ne part pas, la dépense reste enregistrée « Photo en attente » et
 * « Réessayer l'envoi » reprend la même photo, sans en créer une autre.
 */
export const ExpenseFormModalContainer = ({ box, expense, presetCategoryCode, onClose }: ExpenseFormModalContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState<CashExpenseResponse | undefined>(expense);
  const [saved, setSaved] = useState<CashExpenseDetailResponse | null>(null);
  const [createExpense] = useCashExpensesCreateMutation();
  const [updateExpense] = useCashExpensesUpdateMutation();
  const clientId = useRef(crypto.randomUUID());
  const { can } = usePermissions();
  // Gestion des catégories depuis la saisie (droit `CashCategories.Update`) ; la catégorie créée est choisie d'office.
  const canManageCategories = can("CashCategories.Update");
  const [categoryModal, setCategoryModal] = useState<"new" | "manage" | null>(null);
  const [createdCategoryId, setCreatedCategoryId] = useState<string | undefined>(undefined);

  const categories = useCashCategoriesListQuery({});
  const settings = useCashSettingsGetQuery();
  const photoUpload = useCashPhotoUpload({ maxPhotoBytes: settings.data?.maxPhotoBytes ?? DEFAULT_MAX_PHOTO_BYTES });
  const isCreation = edited === undefined;

  const categoryItems = categories.data?.items ?? [];
  const submit = async (values: ExpenseFormValues): Promise<unknown> => {
    try {
      if (edited) {
        const result = await updateExpense({
          boxId: box.id,
          expenseId: edited.id,
          updateCashExpenseRequest: toUpdateExpenseRequest(values, categoryItems, edited.version),
        }).unwrap();
        showNotification({ type: "success", message: t("cash:expense.updated", { number: result.expense.number }) });
        onClose();
        return undefined;
      }
      const result = await createExpense({ boxId: box.id, createCashExpenseRequest: toCreateExpenseRequest(values, categoryItems, clientId.current) }).unwrap();
      const created = result.expense;
      showNotification({ type: "success", message: t("cash:expense.created", { number: created.number }) });
      // Un solde négatif n'est jamais un refus : la dépense est acceptée et signalée (CA-CAI-003.4).
      if (created.marks.includes("Overdraft")) showNotification({ type: "warning", message: t("cash:expense.overdraftNotice", { number: created.number }) });
      if (created.marks.includes("PossibleDuplicate")) showNotification({ type: "warning", message: t("cash:expense.duplicateNotice", { number: created.number }) });
      if (values.photo) {
        const sent = await photoUpload.add(values.photo, { boxId: box.id, expenseId: created.id, number: created.number });
        if (!sent) {
          // La dépense existe : on reste dans la fenêtre pour reprendre l'envoi de la photo, sans rien ressaisir.
          setSaved(created);
          return undefined;
        }
      }
      onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  const preset = presetCategoryCode ? categoryItems.find((category) => category.systemCode === presetCategoryCode) : undefined;
  const initialValues = edited ? expenseToFormValues(edited) : emptyExpenseFormValues(preset ? { categoryId: preset.id } : {});
  const title = edited ? t("cash:expense.editTitle", { number: edited.number }) : preset ? t("cash:expense.advanceTitle") : t("cash:expense.createTitle");

  return (
    <Modal opened onClose={onClose} size="lg" title={title} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      {saved ? (
        <Stack gap="md">
          <Alert color="green" variant="light" icon={<IconCircleCheck aria-hidden />} role="status">
            {t("cash:expense.savedWithoutPhoto", { number: saved.number })}
          </Alert>
          {photoUpload.error ? (
            <Alert color="red" variant="light" icon={<IconAlertTriangle aria-hidden />} role="alert">
              <Stack gap="xs" align="flex-start">
                <Text>{photoUpload.error}</Text>
                {photoUpload.canRetry ? (
                  <Button
                    variant="default"
                    size="compact-md"
                    loading={photoUpload.uploading}
                    onClick={() =>
                      void photoUpload.retry().then((sent) => {
                        if (sent) onClose();
                      })
                    }
                  >
                    {t("cash:photos.retry")}
                  </Button>
                ) : null}
              </Stack>
            </Alert>
          ) : null}
          <Group justify="space-between">
            <Text size="sm" c="dimmed">
              <Ltr>{saved.siteCode} / {saved.number}</Ltr>
            </Text>
            <Button variant="default" onClick={onClose}>
              {t("common:actions.close")}
            </Button>
          </Group>
        </Stack>
      ) : null}
      {!saved && (categories.isError || settings.isError) ? (
        <GenericErrorComponent
          {...describe(categories.error ?? settings.error)}
          onRetry={() => {
            void categories.refetch();
            void settings.refetch();
          }}
        />
      ) : null}
      {!saved && !(categories.data && settings.data) && !categories.isError && !settings.isError ? (
        <Center py="xl">
          <Loader aria-label={t("common:state.loading")} />
        </Center>
      ) : null}
      {!saved && categories.data && settings.data ? (
        <ExpenseForm
          key={edited?.version ?? "new"}
          mode={isCreation ? "create" : "edit"}
          box={box}
          categories={categoryItems}
          settings={settings.data}
          initialValues={initialValues}
          expense={edited}
          onSubmit={submit}
          onCancel={onClose}
          onConflictReload={setEdited}
          onNewCategory={canManageCategories ? () => setCategoryModal("new") : undefined}
          onManageCategories={canManageCategories ? () => setCategoryModal("manage") : undefined}
          selectCategoryId={createdCategoryId}
        />
      ) : null}
      {categoryModal === "new" ? (
        <CashCategoryFormModalContainer onSaved={(created) => setCreatedCategoryId(created.id)} onClose={() => setCategoryModal(null)} />
      ) : null}
      {categoryModal === "manage" ? <CashCategoriesModalContainer onClose={() => setCategoryModal(null)} /> : null}
    </Modal>
  );
};
