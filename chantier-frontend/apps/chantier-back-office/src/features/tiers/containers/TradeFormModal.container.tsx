import { Button, Group, Modal, Stack, TextInput } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useTradesCreateMutation, useTradesUpdateMutation, type TradeResponse } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

export interface TradeFormModalContainerProps {
  /** Métier à modifier ; absent pour une création. */
  trade?: TradeResponse;
  onClose: () => void;
}

/** Création et renommage d'un métier (avec `version`). */
export const TradeFormModalContainer = ({ trade, onClose }: TradeFormModalContainerProps) => {
  const { t } = useTranslation(["team", "common", "errors"]);
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState<TradeResponse | undefined>(trade);
  const [nameFr, setNameFr] = useState(trade?.nameFr ?? "");
  const [nameAr, setNameAr] = useState(trade?.nameAr ?? "");
  const [nameError, setNameError] = useState<string | undefined>(undefined);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [createTrade, createState] = useTradesCreateMutation();
  const [updateTrade, updateState] = useTradesUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    if (nameFr.trim() === "") {
      setNameError(t("team:trades.nameRequired"));
      return;
    }
    setSubmitError(null);
    const body = { nameFr: nameFr.trim(), nameAr: nameAr.trim() === "" ? null : nameAr.trim() };
    try {
      if (edited) await updateTrade({ tradeId: edited.id, updateTradeRequest: { version: edited.version, ...body } }).unwrap();
      else await createTrade({ createTradeRequest: body }).unwrap();
      showNotification({ type: "success", message: t(edited ? "team:trades.updated" : "team:trades.created") });
      onClose();
    } catch (error) {
      if (isApiError(error) && error.code === "METIER_EXISTANT") setNameError(t("errors:METIER_EXISTANT"));
      else setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={edited ? t("team:trades.editTitle") : t("team:trades.createTitle")}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<TradeResponse>
            error={submitError}
            generalTitle={t("team:trades.generalError")}
            conflict={{
              title: t("team:trades.conflictTitle"),
              message: () => t("team:trades.conflictMessage"),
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
            label={t("team:trades.fields.nameFr")}
            required
            maxLength={80}
            error={nameError}
            value={nameFr}
            onChange={(event) => {
              setNameFr(event.currentTarget.value);
              setNameError(undefined);
            }}
          />
          <TextInput
            label={t("team:trades.fields.nameAr")}
            dir="rtl"
            maxLength={80}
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
