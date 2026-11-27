import { Button, Group, Modal, Stack, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useRoomTypesCreateMutation, useRoomTypesUpdateMutation, type RoomTypeResponse } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

export interface RoomTypeFormModalContainerProps {
  /** Type à modifier ; absent pour une création. */
  roomType?: RoomTypeResponse;
  onClose: () => void;
}

/** Création et renommage d'un type de local (avec `version`). */
export const RoomTypeFormModalContainer = ({ roomType, onClose }: RoomTypeFormModalContainerProps) => {
  const { t } = useTranslation(["sites", "common", "errors"]);
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState<RoomTypeResponse | undefined>(roomType);
  const [nameFr, setNameFr] = useState(roomType?.nameFr ?? "");
  const [nameAr, setNameAr] = useState(roomType?.nameAr ?? "");
  const [nameError, setNameError] = useState<string | undefined>(undefined);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [create, createState] = useRoomTypesCreateMutation();
  const [update, updateState] = useRoomTypesUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    if (nameFr.trim() === "") {
      setNameError(t("sites:roomTypesAdmin.nameRequired"));
      return;
    }
    setSubmitError(null);
    const body = { nameFr: nameFr.trim(), nameAr: nameAr.trim() === "" ? null : nameAr.trim() };
    try {
      if (edited) await update({ roomTypeId: edited.id, updateRoomTypeRequest: { version: edited.version, ...body } }).unwrap();
      else await create({ createRoomTypeRequest: body }).unwrap();
      showNotification({ type: "success", message: t(edited ? "sites:roomTypesAdmin.updated" : "sites:roomTypesAdmin.created") });
      onClose();
    } catch (error) {
      if (isApiError(error) && error.code === "TYPE_LOCAL_EXISTANT") setNameError(t("errors:TYPE_LOCAL_EXISTANT"));
      else setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t(edited ? "sites:roomTypesAdmin.editTitle" : "sites:roomTypesAdmin.createTitle")}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<RoomTypeResponse>
            error={submitError}
            generalTitle={t("sites:roomTypesAdmin.generalError")}
            conflict={{
              title: t("sites:conflict.title"),
              message: () => t("sites:roomTypesAdmin.conflictMessage"),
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
            label={t("sites:roomTypesAdmin.fields.nameFr")}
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
            label={t("sites:roomTypesAdmin.fields.nameAr")}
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
