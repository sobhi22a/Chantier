import { Alert, Button, Group, Modal, NumberInput, Stack, Text, TextInput } from "@mantine/core";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useZonesDuplicateMutation, type ZoneResponse } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { parseElevation } from "../types/zoneStructure";

export interface ZoneDuplicateModalContainerProps {
  siteId: string;
  zone: ZoneResponse;
  /** Libellé lisible de la zone copiée. */
  label: string;
  onClose: () => void;
}

/**
 * Copie d'une zone avec tout son contenu (sous-zones et superficies). Un bloc se copie sous un nouveau nom ; une sous-zone se copie à
 * côté de l'originale, numérotée à la suite (une ou plusieurs fois), avec une cote facultative.
 */
export const ZoneDuplicateModalContainer = ({ siteId, zone, label, onClose }: ZoneDuplicateModalContainerProps) => {
  const { t } = useTranslation(["sites", "common"]);
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [duplicate, { isLoading }] = useZonesDuplicateMutation();
  const [clientId] = useState(() => crypto.randomUUID());
  const isBlock = !zone.parentId;
  const [block, setBlock] = useState("");
  const [count, setCount] = useState<string | number>(1);
  const [elevation, setElevation] = useState("");
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const elevationValue = elevation.trim() === "" ? undefined : (parseElevation(elevation) ?? null);

  const submit = async () => {
    setSubmitted(true);
    setError(null);
    if ((isBlock && block.trim() === "") || elevationValue === null) return;
    try {
      const result = await duplicate({
        siteId,
        zoneId: zone.id,
        duplicateZoneRequest: {
          clientId,
          ...(isBlock ? { block: block.trim() } : { count: Number(count) || 1, elevation: elevationValue }),
        },
      }).unwrap();
      showNotification({
        type: "success",
        message: result.created ? t("sites:zones.duplicate.done", { count: result.zones.length }) : t("sites:zones.structure.alreadyDone"),
      });
      onClose();
    } catch (caught) {
      setError(getMessage(caught));
    }
  };

  return (
    <Modal
      opened
      onClose={onClose}
      title={isBlock ? t("sites:zones.duplicate.titleBlock") : t("sites:zones.duplicate.titleZone")}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      <Stack gap="md">
        <Text size="sm">
          <bdi>{label}</bdi>
        </Text>
        <Text size="sm" c="dimmed">
          {t("sites:zones.duplicate.help")}
        </Text>
        {isBlock ? (
          <TextInput
            label={t("sites:zones.duplicate.block")}
            value={block}
            maxLength={50}
            required
            error={submitted && block.trim() === "" ? t("sites:zones.structure.blockRequired") : undefined}
            onChange={(event) => setBlock(event.currentTarget.value)}
          />
        ) : (
          <>
            <NumberInput label={t("sites:zones.duplicate.count")} min={1} max={50} allowDecimal={false} value={count} onChange={setCount} />
            <TextInput
              label={t("sites:zones.duplicate.elevation")}
              description={t("sites:zones.duplicate.elevationHelp")}
              inputMode="decimal"
              value={elevation}
              error={submitted && elevationValue === null ? t("sites:zones.elevationInvalid") : undefined}
              onChange={(event) => setElevation(event.currentTarget.value)}
            />
          </>
        )}
        {error ? (
          <Alert color="red" role="alert">
            {error}
          </Alert>
        ) : null}
        <Group justify="flex-end">
          <Button variant="default" onClick={onClose}>
            {t("common:actions.cancel")}
          </Button>
          <Button loading={isLoading} onClick={() => void submit()}>
            {t("sites:zones.duplicate.save")}
          </Button>
        </Group>
      </Stack>
    </Modal>
  );
};
