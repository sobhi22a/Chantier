import { Button, Group, Modal, Stack, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useSiteTypesCreateMutation, useSiteTypesUpdateMutation, type SiteTypeResponse } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

export interface SiteTypeFormModalContainerProps {
  /** Type à modifier ; absent pour une création. */
  siteType?: SiteTypeResponse;
  onClose: () => void;
}

/** Création et renommage d'un type d'ouvrage (avec `version`). */
export const SiteTypeFormModalContainer = ({ siteType, onClose }: SiteTypeFormModalContainerProps) => {
  const { t } = useTranslation(["sites", "common", "errors"]);
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState<SiteTypeResponse | undefined>(siteType);
  const [nameFr, setNameFr] = useState(siteType?.nameFr ?? "");
  const [nameAr, setNameAr] = useState(siteType?.nameAr ?? "");
  const [nameError, setNameError] = useState<string | undefined>(undefined);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [create, createState] = useSiteTypesCreateMutation();
  const [update, updateState] = useSiteTypesUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    if (nameFr.trim() === "") {
      setNameError(t("sites:siteTypesAdmin.nameRequired"));
      return;
    }
    setSubmitError(null);
    const body = { nameFr: nameFr.trim(), nameAr: nameAr.trim() === "" ? null : nameAr.trim() };
    try {
      if (edited) await update({ siteTypeId: edited.id, updateSiteTypeRequest: { version: edited.version, ...body } }).unwrap();
      else await create({ createSiteTypeRequest: body }).unwrap();
      showNotification({ type: "success", message: t(edited ? "sites:siteTypesAdmin.updated" : "sites:siteTypesAdmin.created") });
      onClose();
    } catch (error) {
      if (isApiError(error) && error.code === "TYPE_OUVRAGE_EXISTANT") setNameError(t("errors:TYPE_OUVRAGE_EXISTANT"));
      else setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t(edited ? "sites:siteTypesAdmin.editTitle" : "sites:siteTypesAdmin.createTitle")}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<SiteTypeResponse>
            error={submitError}
            generalTitle={t("sites:siteTypesAdmin.generalError")}
            conflict={{
              title: t("sites:conflict.title"),
              message: () => t("sites:siteTypesAdmin.conflictMessage"),
              reloadLabel: t("common:actions.reload"),
              onReload: (current) => {
                setEdited(current);
                setNameFr(current.nameFr);
                setNameAr(current.nameAr ?? "");
                setSubmitError(null);
              },
            }}
          />
          <TextInput
            label={t("sites:siteTypesAdmin.fields.nameFr")}
            required
            maxLength={50}
            error={nameError}
            value={nameFr}
            onChange={(event) => {
              setNameFr(event.currentTarget.value);
              setNameError(undefined);
            }}
          />
          <TextInput
            label={t("sites:siteTypesAdmin.fields.nameAr")}
            dir="rtl"
            maxLength={50}
            value={nameAr}
            onChange={(event) => setNameAr(event.currentTarget.value)}
          />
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
