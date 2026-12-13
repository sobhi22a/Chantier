import { ActionIcon, Alert, Button, Group, Modal, NumberInput, Paper, Select, Stack, Text, TextInput } from "@mantine/core";
import { IconPlus, IconX } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useZonesCreateStructureMutation, type ZoneResponse } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { useRoomTypeName, useRoomTypes } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { RoomTypeFormModalContainer } from "./RoomTypeFormModal.container";

import {
  defaultLevels,
  isLevelValid,
  MAX_STRUCTURE_ENTRIES,
  MAX_STRUCTURE_LEVELS,
  MAX_STRUCTURE_ZONES,
  newLevel,
  parseCount,
  structureDepth,
  structureRoomTypes,
  structureZoneCount,
  toStructureRequest,
  type LevelDraft,
} from "../types/zoneStructure";

export interface ZoneStructureModalContainerProps {
  siteId: string;
  /** Zone qui reçoit les sous-zones ; absente pour un nouveau bloc. */
  parent?: ZoneResponse;
  /** Libellé lisible du parent (`Bloc A · +3,20 m · Étage 02`). */
  parentLabel?: string;
  onClose: () => void;
}

/**
 * « Créer un bloc » / « Ajouter des sous-zones » : on décrit les niveaux (6 étages, 4 appartements par étage, 3 chambres par
 * appartement, avec superficies et cotes) et le serveur crée toutes les zones d'un coup.
 */
export const ZoneStructureModalContainer = ({ siteId, parent, parentLabel, onClose }: ZoneStructureModalContainerProps) => {
  const { t } = useTranslation(["sites", "common"]);
  const roomTypeName = useRoomTypeName();
  const roomTypes = useRoomTypes();
  const { can } = usePermissions();
  const [creatingType, setCreatingType] = useState(false);
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [createStructure, { isLoading }] = useZonesCreateStructureMutation();
  // Créé à l'ouverture : un renvoi ne crée rien de plus.
  const [clientId] = useState(() => crypto.randomUUID());
  const [block, setBlock] = useState("");
  const [levels, setLevels] = useState<LevelDraft[]>(() => defaultLevels(parent));
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const counted = levels.map((level) => ({ count: parseCount(level.count) ?? 0, sameLevel: level.sameLevel }));
  const tooMany = structureZoneCount(counted) > MAX_STRUCTURE_ZONES;
  const total = structureZoneCount(counted) + (parent ? 0 : 1);
  const depth = structureDepth(levels);

  const patch = (key: number, change: Partial<LevelDraft>) =>
    setLevels((previous) => previous.map((level) => (level.key === key ? { ...level, ...change } : level)));

  // Retirer le premier niveau d'une profondeur : le suivant « au même niveau » en devient le premier.
  const removeLevel = (key: number) =>
    setLevels((previous) => {
      const index = previous.findIndex((level) => level.key === key);
      const wasLeader = index === 0 || !previous[index].sameLevel;
      return previous.filter((level) => level.key !== key).map((level, position) => (position === index && wasLeader ? { ...level, sameLevel: false } : level));
    });

  // Nouvelle zone au même niveau : premier type de la liste que le groupe n'a pas encore (couloir, sanitaires…), hors hiérarchie.
  const addSibling = () =>
    setLevels((previous) => {
      const group: string[] = [];
      for (let index = previous.length - 1; index >= 0; index--) {
        group.push(previous[index].roomType);
        if (!previous[index].sameLevel) break;
      }
      const preferred = ["Corridor", "Sanitary", "Kitchen", ...codes].find((code) => codes.includes(code) && !group.includes(code) && code !== "Floor" && code !== "Apartment");
      return [...previous, newLevel(preferred ?? "Corridor", 1, true)];
    });

  const submit = async () => {
    setSubmitted(true);
    setError(null);
    if (!parent && block.trim() === "") return;
    if (!levels.every(isLevelValid)) {
      setError(t("sites:zones.structure.invalid"));
      return;
    }
    if (tooMany) return;
    try {
      const result = await createStructure({
        siteId,
        createZoneStructureRequest: toStructureRequest(clientId, levels, parent ? { parentId: parent.id } : { block }),
      }).unwrap();
      showNotification({
        type: "success",
        message: result.created ? t("sites:zones.structure.created", { count: result.zones.length }) : t("sites:zones.structure.alreadyDone"),
      });
      onClose();
    } catch (caught) {
      setError(getMessage(caught));
    }
  };

  // Un type déjà choisi par un niveau reste proposé même s'il vient d'être désactivé.
  const codes = structureRoomTypes(roomTypes);
  const typeOptions = [...new Set([...codes, ...levels.map((level) => level.roomType)])].map((type) => ({ value: type, label: roomTypeName(type) }));

  return (
    <Modal
      opened
      onClose={onClose}
      size="lg"
      title={parent ? t("sites:zones.structure.titleChildren") : t("sites:zones.structure.titleBlock")}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      <Stack gap="md">
        {parent && parentLabel ? <Text size="sm">{t("sites:zones.structure.inside", { zone: parentLabel })}</Text> : null}
        {!parent ? (
          <TextInput
            label={t("sites:zones.structure.block")}
            placeholder={t("sites:zones.structure.blockHint")}
            value={block}
            maxLength={50}
            required
            error={submitted && block.trim() === "" ? t("sites:zones.structure.blockRequired") : undefined}
            onChange={(event) => setBlock(event.currentTarget.value)}
          />
        ) : null}
        {levels.map((level, index) => (
          <Paper
            key={level.key}
            withBorder
            p="sm"
            radius="md"
            // Un niveau « au même niveau » est décalé et repéré par un liseré : il appartient à la profondeur du précédent.
            ml={level.sameLevel ? "lg" : undefined}
            style={level.sameLevel ? { borderInlineStartWidth: 4, borderInlineStartColor: "#ffc300" } : undefined}
          >
            <Stack gap="xs">
              <Group justify="space-between">
                <Text fw={700}>
                  {level.sameLevel
                    ? t("sites:zones.structure.sameLevel")
                    : t("sites:zones.structure.level", { n: structureDepth(levels.slice(0, index + 1)) })}
                </Text>
                {levels.length > 1 ? (
                  <ActionIcon variant="subtle" color="gray" aria-label={t("sites:zones.structure.removeLevel")} onClick={() => removeLevel(level.key)}>
                    <IconX size={18} aria-hidden />
                  </ActionIcon>
                ) : null}
              </Group>
              <Group grow align="flex-start">
                <Select
                  label={t("sites:zones.structure.type")}
                  data={typeOptions}
                  value={level.roomType}
                  allowDeselect={false}
                  onChange={(value) => value && patch(level.key, { roomType: value })}
                />
                <NumberInput
                  label={t("sites:zones.structure.count")}
                  min={1}
                  max={200}
                  allowDecimal={false}
                  value={level.count}
                  error={submitted && parseCount(level.count) === null ? t("sites:zones.structure.countInvalid") : undefined}
                  onChange={(value) => patch(level.key, { count: String(value) })}
                />
              </Group>
              <Group grow align="flex-start">
                <TextInput
                  label={t("sites:zones.structure.area")}
                  inputMode="decimal"
                  value={level.area}
                  error={submitted && !isLevelValid(level) ? t("sites:zones.areaInvalid") : undefined}
                  onChange={(event) => patch(level.key, { area: event.currentTarget.value })}
                />
                <TextInput
                  label={t("sites:zones.structure.startNumber")}
                  inputMode="numeric"
                  value={level.startNumber}
                  onChange={(event) => patch(level.key, { startNumber: event.currentTarget.value })}
                />
              </Group>
              <Group grow align="flex-start">
                <TextInput
                  label={t("sites:zones.structure.elevationStart")}
                  inputMode="decimal"
                  value={level.elevationStart}
                  onChange={(event) => patch(level.key, { elevationStart: event.currentTarget.value })}
                />
                <TextInput
                  label={t("sites:zones.structure.elevationStep")}
                  inputMode="decimal"
                  value={level.elevationStep}
                  onChange={(event) => patch(level.key, { elevationStep: event.currentTarget.value })}
                />
              </Group>
            </Stack>
          </Paper>
        ))}
        <Group>
          {levels.length < MAX_STRUCTURE_ENTRIES ? (
            <Button variant="light" leftSection={<IconPlus size={16} aria-hidden />} onClick={addSibling}>
              {t("sites:zones.structure.addSibling")}
            </Button>
          ) : null}
          {depth < MAX_STRUCTURE_LEVELS && levels.length < MAX_STRUCTURE_ENTRIES ? (
            <Button variant="subtle" leftSection={<IconPlus size={16} aria-hidden />} onClick={() => setLevels((previous) => [...previous, newLevel("Bedroom", 1)])}>
              {t("sites:zones.structure.addLevel")}
            </Button>
          ) : null}
        </Group>
        {can(PERMISSIONS_RESOURCES.ROOM_TYPES, "Create") ? (
          <Group>
            <Button variant="subtle" leftSection={<IconPlus size={16} aria-hidden />} onClick={() => setCreatingType(true)}>
              {t("sites:zones.structure.newType")}
            </Button>
          </Group>
        ) : null}
        <Text fw={700} c={tooMany ? "red" : undefined}>
          {tooMany ? t("sites:zones.structure.tooMany") : t("sites:zones.structure.total", { count: total })}
        </Text>
        {error ? (
          <Alert color="red" role="alert">
            {error}
          </Alert>
        ) : null}
        <Group justify="flex-end">
          <Button variant="default" onClick={onClose}>
            {t("common:actions.cancel")}
          </Button>
          <Button loading={isLoading} disabled={tooMany} onClick={() => void submit()}>
            {t("sites:zones.structure.save")}
          </Button>
        </Group>
      </Stack>
      {creatingType ? <RoomTypeFormModalContainer onClose={() => setCreatingType(false)} /> : null}
    </Modal>
  );
};
