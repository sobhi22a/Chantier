import { Button, Group, Modal, Stack, Text, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { useRequestStatusesSaveSettingMutation, type RequestStatus, type RequestStatusSettingResponse } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { StatusColorSelect } from "../components/StatusColorSelect.component";

const LABEL_MAX = 30;

/** Libellé (français, arabe) et couleur d'un statut système ; un champ vide revient à la valeur d'origine. */
export const SystemStatusFormModalContainer = ({
  status,
  setting,
  onClose,
}: {
  status: RequestStatus;
  setting?: RequestStatusSettingResponse;
  onClose: () => void;
}) => {
  const { t } = useTranslation(["materials", "common"]);
  const { showNotification } = useNotifications();
  const [labelFr, setLabelFr] = useState(setting?.labelFr ?? "");
  const [labelAr, setLabelAr] = useState(setting?.labelAr ?? "");
  const [color, setColor] = useState<string | null>(setting?.color ?? null);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [save, { isLoading }] = useRequestStatusesSaveSettingMutation();
  const original = t(`materials:status.${status}`);

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isLoading) return;
    setSubmitError(null);
    try {
      await save({
        status,
        requestStatusSettingRequest: { labelFr: labelFr.trim() || null, labelAr: labelAr.trim() || null, color },
      }).unwrap();
      showNotification({ type: "success", message: t("materials:statusAdmin.saved") });
      onClose();
    } catch (error) {
      setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t("materials:statusAdmin.systemTitle", { status: original })}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<never> error={submitError} generalTitle={t("materials:statusAdmin.generalError")} />
          <Text size="sm" c="dimmed">
            {t("materials:statusAdmin.systemHelp")}
          </Text>
          <TextInput
            label={t("materials:statusAdmin.labelFr")}
            maxLength={LABEL_MAX}
            value={labelFr}
            onChange={(event) => setLabelFr(event.currentTarget.value)}
          />
          <TextInput
            label={t("materials:statusAdmin.labelAr")}
            dir="rtl"
            maxLength={LABEL_MAX}
            value={labelAr}
            onChange={(event) => setLabelAr(event.currentTarget.value)}
          />
          <StatusColorSelect label={t("materials:statusAdmin.color")} value={color} onChange={setColor} clearable />
          <Group justify="flex-end">
            <Button variant="default" onClick={onClose} disabled={isLoading}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isLoading}>
              {t("common:actions.save")}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
