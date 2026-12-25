import { ActionIcon, Badge, Button, Center, Group, Loader, Modal, Stack, Text } from "@mantine/core";
import { IconEye, IconEyeOff, IconPencil, IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useCashCategoriesActivateMutation,
  useCashCategoriesDeactivateMutation,
  useCashCategoriesListQuery,
  type CashCategoryResponse,
} from "@chantier-frontend/api-core";
import { pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";
import { GenericErrorComponent, useNotifications } from "@chantier-frontend/user-interface";

import { CashCategoryFormModalContainer } from "./CashCategoryFormModal.container";

export interface CashCategoriesModalContainerProps {
  onClose: () => void;
}

/**
 * « Gérer les catégories » : toutes les catégories (désactivées comprises) avec ajout, modification, désactivation et réactivation.
 * Une catégorie ne se supprime pas (des dépenses la référencent) : « Désactiver » la retire de la saisie. « Avance ouvrier »
 * (catégorie du système) ne se désactive pas.
 */
export const CashCategoriesModalContainer = ({ onClose }: CashCategoriesModalContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { language } = useLanguage();
  const { describe } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const categories = useCashCategoriesListQuery({ includeInactive: true });
  const [activate] = useCashCategoriesActivateMutation();
  const [deactivate] = useCashCategoriesDeactivateMutation();
  const [form, setForm] = useState<{ category?: CashCategoryResponse } | null>(null);
  const [busyId, setBusyId] = useState<string | null>(null);

  const toggle = async (category: CashCategoryResponse) => {
    setBusyId(category.id);
    try {
      if (category.isActive) await deactivate({ categoryId: category.id }).unwrap();
      else await activate({ categoryId: category.id }).unwrap();
      showNotification({ type: "success", message: t(category.isActive ? "cash:categories.disabledDone" : "cash:categories.enabledDone") });
    } catch (error) {
      showNotification({ type: "error", message: describe(error).message ?? t("cash:categories.generalError") });
    } finally {
      setBusyId(null);
    }
  };

  return (
    <Modal opened onClose={onClose} size="lg" title={t("cash:categories.title")} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
      <Stack gap="sm">
        <Group justify="flex-end">
          <Button leftSection={<IconPlus size={16} aria-hidden />} onClick={() => setForm({})}>
            {t("cash:categories.new")}
          </Button>
        </Group>
        {categories.isLoading ? (
          <Center py="md">
            <Loader aria-label={t("common:state.loading")} />
          </Center>
        ) : null}
        {categories.isError ? <GenericErrorComponent {...describe(categories.error)} onRetry={() => void categories.refetch()} /> : null}
        {(categories.data?.items ?? []).map((category) => (
          <Group key={category.id} justify="space-between" wrap="nowrap" data-testid="cash-category-row">
            <Stack gap={2}>
              <Text fw={600} c={category.isActive ? undefined : "dimmed"}>
                {pickLocalizedName({ name: category.nameFr, nameAr: category.nameAr }, language)}
              </Text>
              <Group gap="xs">
                {!category.isActive ? <Badge color="gray">{t("cash:categories.disabled")}</Badge> : null}
                {category.systemCode ? <Badge variant="light">{t("cash:categories.system")}</Badge> : null}
                {category.requiresPerson ? <Badge variant="light">{t("cash:categories.requiresPerson")}</Badge> : null}
                {category.requiresNote ? <Badge variant="light">{t("cash:categories.requiresNote")}</Badge> : null}
              </Group>
            </Stack>
            <Group gap="xs" wrap="nowrap">
              <ActionIcon variant="subtle" aria-label={t("cash:categories.edit")} onClick={() => setForm({ category })}>
                <IconPencil size={18} aria-hidden />
              </ActionIcon>
              {category.systemCode ? null : (
                <ActionIcon
                  variant="subtle"
                  aria-label={t(category.isActive ? "cash:categories.disable" : "cash:categories.enable")}
                  loading={busyId === category.id}
                  onClick={() => void toggle(category)}
                >
                  {category.isActive ? <IconEyeOff size={18} aria-hidden /> : <IconEye size={18} aria-hidden />}
                </ActionIcon>
              )}
            </Group>
          </Group>
        ))}
      </Stack>
      {form ? <CashCategoryFormModalContainer key={form.category?.id ?? "new"} category={form.category} onClose={() => setForm(null)} /> : null}
    </Modal>
  );
};
