import { Button, Group, Modal, Select, Stack, Text, TextInput } from "@mantine/core";
import { IconBookmark, IconTrash } from "@tabler/icons-react";
import { useState, type KeyboardEvent } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useRequestTemplatesCreateMutation,
  useRequestTemplatesDeleteMutation,
  useRequestTemplatesListQuery,
  type RequestTemplateResponse,
} from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { useNotifications } from "@chantier-frontend/user-interface";

import { toTemplateLine } from "../types/requestTemplates";
import type { RequestFormValues } from "../types/requestForm.zod";

const NAME_MAX = 80;

export interface RequestTemplatesContainerProps {
  /** Un modèle s'ajoute à la demande d'un chantier : le chantier se choisit d'abord. */
  siteChosen: boolean;
  /** Produits complets de la saisie en cours : ceux qu'un nouveau modèle garderait. */
  lines: readonly RequestFormValues[];
  onApply: (template: RequestTemplateResponse) => void;
}

/**
 * Modèles de demande (« Coulage de dalle ») dans le formulaire : en reprendre un, enregistrer la saisie comme modèle, en
 * supprimer. Communs à tous les chantiers ; ils ne gardent que les produits et leurs quantités avec unité.
 * Rien ici n'est un `<form>` : la fenêtre est ouverte depuis le formulaire de demande, qui ne doit pas partir avec elle.
 */
export const RequestTemplatesContainer = ({ siteChosen, lines, onApply }: RequestTemplatesContainerProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const { can } = usePermissions();
  const { describe } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const { data: templates = [] } = useRequestTemplatesListQuery();
  const [createTemplate, creation] = useRequestTemplatesCreateMutation();
  const [deleteTemplate] = useRequestTemplatesDeleteMutation();
  const [saving, setSaving] = useState(false);
  const [managing, setManaging] = useState(false);
  const [name, setName] = useState("");
  const [nameError, setNameError] = useState<string | null>(null);
  /** Un premier clic arme la suppression, le second la fait. */
  const [armed, setArmed] = useState<string | null>(null);

  const canSave = can("RequestTemplates.Create") && lines.length > 0;
  const canDelete = can("RequestTemplates.Delete") && templates.length > 0;
  if (templates.length === 0 && !canSave) return null;

  const open = () => {
    setName("");
    setNameError(null);
    setSaving(true);
  };

  const save = async () => {
    const wanted = name.trim();
    if (wanted === "") {
      setNameError(t("materials:templates.nameRequired"));
      return;
    }
    try {
      const saved = await createTemplate({ createRequestTemplateRequest: { name: wanted, lines: lines.map(toTemplateLine) } }).unwrap();
      showNotification({ type: "success", message: t("materials:templates.saved", { name: saved.name }) });
      setSaving(false);
    } catch (error) {
      setNameError(describe(error).message);
    }
  };

  const onNameKey = (event: KeyboardEvent<HTMLInputElement>) => {
    if (event.key !== "Enter") return;
    event.preventDefault();
    void save();
  };

  const remove = async (template: RequestTemplateResponse) => {
    if (armed !== template.id) {
      setArmed(template.id);
      return;
    }
    try {
      await deleteTemplate({ templateId: template.id }).unwrap();
      showNotification({ type: "success", message: t("materials:templates.deleted", { name: template.name }) });
    } catch (error) {
      showNotification({ type: "error", message: describe(error).message });
    }
    setArmed(null);
  };

  return (
    <Group align="flex-end" wrap="wrap" gap="sm">
      {templates.length > 0 ? (
        <Select
          label={t("materials:templates.pick")}
          placeholder={t("materials:templates.pickPlaceholder")}
          description={siteChosen ? undefined : t("materials:templates.needsSite")}
          nothingFoundMessage={t("materials:templates.none")}
          searchable
          disabled={!siteChosen}
          data={templates.map((template) => ({ value: template.id, label: template.name }))}
          value={null}
          onChange={(id) => {
            const chosen = templates.find((template) => template.id === id);
            if (chosen) onApply(chosen);
          }}
        />
      ) : null}
      {canSave ? (
        <Button variant="subtle" leftSection={<IconBookmark size={16} aria-hidden />} onClick={open}>
          {t("materials:templates.save")}
        </Button>
      ) : null}
      {canDelete ? (
        <Button
          variant="subtle"
          color="gray"
          onClick={() => {
            setArmed(null);
            setManaging(true);
          }}
        >
          {t("materials:templates.manage")}
        </Button>
      ) : null}

      <Modal opened={saving} onClose={() => setSaving(false)} title={t("materials:templates.saveTitle")} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
        <Stack gap="md">
          <TextInput
            label={t("materials:templates.name")}
            placeholder={t("materials:templates.namePlaceholder")}
            description={t("materials:templates.lines", { count: lines.length })}
            required
            maxLength={NAME_MAX}
            value={name}
            onChange={(event) => {
              setName(event.currentTarget.value);
              setNameError(null);
            }}
            onKeyDown={onNameKey}
            error={nameError}
            data-autofocus
          />
          <Group justify="flex-end">
            <Button variant="default" onClick={() => setSaving(false)}>
              {t("common:actions.cancel")}
            </Button>
            <Button loading={creation.isLoading} onClick={() => void save()}>
              {t("common:actions.save")}
            </Button>
          </Group>
        </Stack>
      </Modal>

      <Modal opened={managing} onClose={() => setManaging(false)} title={t("materials:templates.manageTitle")} closeButtonProps={{ "aria-label": t("common:actions.close") }}>
        <Stack gap="xs" component="ul" m={0} p={0}>
          {templates.length === 0 ? <Text c="dimmed">{t("materials:templates.none")}</Text> : null}
          {templates.map((template) => (
            <Group component="li" key={template.id} justify="space-between" wrap="nowrap">
              <div>
                <Text fw={700} size="sm">
                  <bdi>{template.name}</bdi>
                </Text>
                <Text size="xs" c="dimmed">
                  {t("materials:templates.lines", { count: template.lines.length })}
                </Text>
              </div>
              <Button
                size="compact-md"
                color="red"
                variant={armed === template.id ? "filled" : "subtle"}
                leftSection={<IconTrash size={14} aria-hidden />}
                onClick={() => void remove(template)}
              >
                {t(armed === template.id ? "materials:templates.confirmDelete" : "materials:templates.delete", { name: template.name })}
              </Button>
            </Group>
          ))}
        </Stack>
      </Modal>
    </Group>
  );
};
