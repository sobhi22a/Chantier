import { Button, Group, Modal, NumberInput, Select, Stack, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import {
  isApiError,
  useRequestStatusesCreateMutation,
  useRequestStatusesUpdateMutation,
  type RequestStatus,
  type RequestSubStatusResponse,
} from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { useRequestStatusDisplay } from "../../materials/containers/useRequestStatusDisplay";
import { REQUEST_STATUSES } from "../../materials/types/requestTypes";
import { StatusColorSelect } from "../components/StatusColorSelect.component";

const NAME_MAX = 50;

/** Création et modification (avec `version`) d'un sous-statut ; son statut système ne change plus après la création. */
export const SubStatusFormModalContainer = ({ subStatus, onClose }: { subStatus?: RequestSubStatusResponse; onClose: () => void }) => {
  const { t } = useTranslation(["materials", "common", "errors"]);
  const { showNotification } = useNotifications();
  const display = useRequestStatusDisplay();
  const [edited, setEdited] = useState(subStatus);
  const [parent, setParent] = useState<string | null>(subStatus?.parentStatus ?? null);
  const [nameFr, setNameFr] = useState(subStatus?.nameFr ?? "");
  const [nameAr, setNameAr] = useState(subStatus?.nameAr ?? "");
  const [color, setColor] = useState<string | null>(subStatus?.color ?? "blue");
  const [sortOrder, setSortOrder] = useState<number>(subStatus?.sortOrder ?? 0);
  const [errors, setErrors] = useState<{ parent?: string; nameFr?: string }>({});
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [create, createState] = useRequestStatusesCreateMutation();
  const [update, updateState] = useRequestStatusesUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    const next = {
      parent: parent === null ? t("materials:statusAdmin.parentRequired") : undefined,
      nameFr: nameFr.trim() === "" ? t("materials:statusAdmin.nameRequired") : undefined,
    };
    setErrors(next);
    if (next.parent || next.nameFr || color === null) return;
    setSubmitError(null);
    const body = { nameFr: nameFr.trim(), nameAr: nameAr.trim() || null, color, sortOrder };
    try {
      if (edited) await update({ subStatusId: edited.id, updateSubStatusRequest: { version: edited.version, ...body } }).unwrap();
      else await create({ createSubStatusRequest: { parentStatus: parent as RequestStatus, ...body } }).unwrap();
      showNotification({ type: "success", message: t("materials:statusAdmin.saved") });
      onClose();
    } catch (error) {
      if (isApiError(error) && error.code === "SOUS_STATUT_EXISTANT") setErrors({ nameFr: t("errors:SOUS_STATUT_EXISTANT") });
      else setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t(edited ? "materials:statusAdmin.editTitle" : "materials:statusAdmin.createTitle")}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<RequestSubStatusResponse>
            error={submitError}
            generalTitle={t("materials:statusAdmin.generalError")}
            conflict={{
              title: t("materials:form.conflictTitle"),
              message: () => t("materials:statusAdmin.conflictMessage"),
              reloadLabel: t("common:actions.reload"),
              onReload: (current) => {
                setEdited(current);
                setNameFr(current.nameFr);
                setNameAr(current.nameAr ?? "");
                setColor(current.color);
                setSortOrder(current.sortOrder);
                setSubmitError(null);
              },
            }}
          />
          <Select
            label={t("materials:statusAdmin.parent")}
            required
            disabled={edited !== undefined}
            allowDeselect={false}
            error={errors.parent}
            data={REQUEST_STATUSES.map((status) => ({ value: status, label: display.label(status) }))}
            value={parent}
            onChange={setParent}
          />
          <TextInput
            label={t("materials:statusAdmin.nameFr")}
            required
            maxLength={NAME_MAX}
            error={errors.nameFr}
            value={nameFr}
            onChange={(event) => {
              setNameFr(event.currentTarget.value);
              setErrors({});
            }}
          />
          <TextInput
            label={t("materials:statusAdmin.nameAr")}
            dir="rtl"
            maxLength={NAME_MAX}
            value={nameAr}
            onChange={(event) => setNameAr(event.currentTarget.value)}
          />
          <StatusColorSelect label={t("materials:statusAdmin.color")} value={color} onChange={setColor} />
          <NumberInput
            label={t("materials:statusAdmin.sortOrder")}
            min={0}
            max={999}
            allowDecimal={false}
            value={sortOrder}
            onChange={(value) => setSortOrder(typeof value === "number" ? value : 0)}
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
