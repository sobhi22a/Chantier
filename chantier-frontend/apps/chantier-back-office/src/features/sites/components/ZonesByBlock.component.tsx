import { ActionIcon, Badge, Button, Group, Progress, Stack, Text, Tooltip, UnstyledButton, VisuallyHidden } from "@mantine/core";
import {
  IconArchive,
  IconArchiveOff,
  IconChevronDown,
  IconChevronRight,
  IconChevronUp,
  IconCopy,
  IconPencil,
  IconPlus,
  IconTrash,
  IconUserPlus,
} from "@tabler/icons-react";
import { useState, type CSSProperties } from "react";
import { useTranslation } from "react-i18next";

import type { ZoneResponse, ZoneWorkerResponse } from "@chantier-frontend/api-core";
import {
  buildZoneLabelParts,
  formatZoneLabel,
  Ltr,
  pickLocalizedName,
  QuantityText,
  useLanguage,
  useRoomTypeName,
  ZONE_LABEL_SEPARATOR,
} from "@chantier-frontend/i18n";

import { groupZonesByBlock } from "../types/zoneGrouping";

/** Au-delà de ce nombre de zones, les blocs sont repliés à l'ouverture (fiche légère même avec 5 000 zones). */
export const COLLAPSE_ABOVE_ZONES = 150;
/** Nombre de zones affichées d'un bloc à l'ouverture, puis ajoutées à chaque « Afficher plus ». */
export const ZONES_PER_STEP = 100;

export interface ZonesByBlockProps {
  zones: readonly ZoneResponse[];
  /** Actions absentes (et non grisées) quand l'utilisateur n'a pas la permission ou que le chantier est archivé. */
  canEdit: boolean;
  canArchive: boolean;
  onEdit: (zone: ZoneResponse) => void;
  onArchive: (zone: ZoneResponse) => void;
  onRestore: (zone: ZoneResponse) => void;
  /** Ajouter des sous-zones, copier : absents sans le droit de créer une zone. */
  onAddChildren?: (zone: ZoneResponse) => void;
  onDuplicate?: (zone: ZoneResponse) => void;
  /** Supprimer (tant que rien ne s'y rapporte) : absent sans le droit de supprimer une zone. */
  onDelete?: (zone: ZoneResponse) => void;
  /** Ouvriers de chaque zone (tâches non annulées) ; absent sans le droit de voir les tâches. */
  workersByZone?: ReadonlyMap<string, readonly ZoneWorkerResponse[]>;
  /** Confier un travail sur une zone ; absent sans le droit de créer une tâche. */
  onAssign?: (zone: ZoneResponse) => void;
  /** Saisir l'avancement ou terminer un travail ; absents sans le droit de modifier une tâche. */
  onProgress?: (worker: ZoneWorkerResponse) => void;
  onComplete?: (worker: ZoneWorkerResponse) => void;
}

/**
 * Titre d'une ligne de zone : cote en pastille, puis le local. Le séparateur reste dans le texte (lecteurs d'écran,
 * copier-coller) : `+3,40 m · Classe 02`.
 */
const ZoneTitle = ({ zone }: { zone: ZoneResponse }) => {
  const { t } = useTranslation(["sites", "common"]);
  const roomTypeName = useRoomTypeName();
  const { elevation, room } = buildZoneLabelParts(zone, { roomTypeName, meter: t("common:units.meter") });

  return (
    <div className="zone-row__title">
      {elevation ? (
        <span className="zone-row__elevation">
          <Ltr>{elevation}</Ltr>
        </span>
      ) : null}
      {elevation && room ? <VisuallyHidden component="span">{ZONE_LABEL_SEPARATOR}</VisuallyHidden> : null}
      {room ? (
        <bdi className="zone-row__room">{room}</bdi>
      ) : elevation ? null : (
        <span className="zone-row__room">{t("sites:zones.wholeBlock")}</span>
      )}
    </div>
  );
};

/**
 * Zones groupées par bloc ; dans chaque bloc, du plus bas au plus haut, cote signée (`+3,40 m`).
 * Performance (S-1) : au-delà de 150 zones les blocs sont repliés, et un bloc ouvert montre ses zones par tranches de
 * 100. Le nombre de nœuds du DOM reste borné quel que soit le nombre de zones du chantier.
 */
export const ZonesByBlock = ({
  zones,
  canEdit,
  canArchive,
  onEdit,
  onArchive,
  onRestore,
  onAddChildren,
  onDuplicate,
  onDelete,
  workersByZone,
  onAssign,
  onProgress,
  onComplete,
}: ZonesByBlockProps) => {
  const { t } = useTranslation(["sites", "common", "team"]);
  const roomTypeName = useRoomTypeName();
  const { language } = useLanguage();
  // Choix de l'utilisateur seulement ; sans choix, l'état par défaut dépend du nombre total de zones (pas d'effet).
  const [toggled, setToggled] = useState<ReadonlyMap<string, boolean>>(new Map());
  const [shown, setShown] = useState<ReadonlyMap<string, number>>(new Map());
  // Nœuds (étage, appartement…) dépliés par l'utilisateur : par défaut tout est replié.
  const [unfolded, setUnfolded] = useState<ReadonlySet<string>>(new Set());
  const openByDefault = zones.length <= COLLAPSE_ABOVE_ZONES;

  const isOpen = (block: string): boolean => toggled.get(block) ?? openByDefault;
  const toggle = (block: string) => setToggled((previous) => new Map(previous).set(block, !isOpen(block)));
  const toggleNode = (id: string) =>
    setUnfolded((previous) => {
      const next = new Set(previous);
      if (!next.delete(id)) next.add(id);
      return next;
    });
  const showMore = (block: string) =>
    setShown((previous) => new Map(previous).set(block, (previous.get(block) ?? ZONES_PER_STEP) + ZONES_PER_STEP));

  // Texte lu par les lecteurs d'écran pour les boutons d'action : libellé complet de la zone.
  const plainLabel = (zone: ZoneResponse): string =>
    formatZoneLabel(zone, {
      roomTypeName,
      meter: t("common:units.meter"),
    });
  const byId = new Map(zones.map((zone) => [zone.id, zone] as const));
  const childCount = new Map<string, number>();
  for (const zone of zones) {
    if (zone.parentId) childCount.set(zone.parentId, (childCount.get(zone.parentId) ?? 0) + 1);
  }

  return (
    <Stack gap="md">
      {groupZonesByBlock(zones).map((group) => {
        const open = isOpen(group.block);
        const visibleCount = shown.get(group.block) ?? ZONES_PER_STEP;
        // Ordre d'arbre : le parent précède ses enfants ; une zone sous un nœud replié n'est pas affichée.
        const depthOf = new Map<string, number>();
        const hidden = new Set<string>();
        const rows: ZoneResponse[] = [];
        for (const zone of group.zones) {
          const parent = zone.parentId && byId.has(zone.parentId) ? zone.parentId : null;
          depthOf.set(zone.id, parent && depthOf.has(parent) ? (depthOf.get(parent) ?? 0) + 1 : 0);
          if (parent && (hidden.has(parent) || !unfolded.has(parent))) {
            hidden.add(zone.id);
            continue;
          }
          rows.push(zone);
        }
        const visibleZones = rows.slice(0, visibleCount);
        const regionId = `zones-block-${group.block}`;

        return (
          <section key={group.block} aria-label={group.block} className="zone-block">
            <UnstyledButton
              onClick={() => toggle(group.block)}
              aria-expanded={open}
              aria-controls={regionId}
              className="zone-block__toggle"
              w="100%"
              px="md"
              py="sm"
            >
              <Group justify="space-between" wrap="nowrap">
                <Group gap="xs" wrap="nowrap">
                  {open ? <IconChevronUp size={18} aria-hidden /> : <IconChevronDown size={18} aria-hidden />}
                  <Text component="h3" fw={700} m={0}>
                    <bdi>{group.block}</bdi>
                  </Text>
                </Group>
                <Text size="sm" fw={700} className="zone-block__count">
                  {t("sites:zones.blockCount", { count: group.zones.length })}
                </Text>
              </Group>
            </UnstyledButton>
            <div id={regionId} hidden={!open}>
              {open ? (
                <div className="zone-block__body">
                  <ul className="zone-tree">
                    {visibleZones.map((zone) => {
                      const archived = zone.archivedAt !== null;
                      const hasArea = zone.area !== null && zone.area !== undefined;
                      const contained = childCount.get(zone.id) ?? 0;
                      const depth = depthOf.get(zone.id) ?? 0;
                      const isFolded = !unfolded.has(zone.id);
                      return (
                        <li
                          key={zone.id}
                          className="zone-row"
                          style={{ "--zone-depth": Math.min(depth, 6) } as CSSProperties}
                          data-archived={archived || undefined}
                          data-nested={depth > 0 ? true : undefined}
                          data-parent={contained > 0 ? true : undefined}
                        >
                          <div className="zone-row__main">
                            {contained > 0 ? (
                              <Tooltip label={t(isFolded ? "sites:zones.tooltips.expand" : "sites:zones.tooltips.collapse")} withArrow openDelay={300}>
                                <ActionIcon
                                  variant="subtle"
                                  color="gray"
                                  className="zone-row__fold"
                                  aria-expanded={!isFolded}
                                  aria-label={t(isFolded ? "sites:zones.expandAria" : "sites:zones.collapseAria", { zone: plainLabel(zone) })}
                                  onClick={() => toggleNode(zone.id)}
                                >
                                  {isFolded ? <IconChevronRight size={18} aria-hidden className="zone-row__chevron" /> : <IconChevronDown size={18} aria-hidden />}
                                </ActionIcon>
                              </Tooltip>
                            ) : (
                              <span className="zone-row__fold" aria-hidden />
                            )}
                            <ZoneTitle zone={zone} />
                            {hasArea || archived || contained > 0 ? (
                              <Group gap={6} wrap="nowrap" className="zone-row__badges">
                                {contained > 0 ? (
                                  <Badge variant="light" color="gray" tt="none" size="md">
                                    {t("sites:zones.blockCount", { count: contained })}
                                  </Badge>
                                ) : null}
                                {hasArea ? (
                                  <Badge variant="outline" color="gray" tt="none" size="md">
                                    <QuantityText quantity={{ value: zone.area as number, unit: "m2" }} />
                                  </Badge>
                                ) : null}
                                {archived ? (
                                  <Badge color="gray" variant="light" size="md" leftSection={<IconArchive size={14} aria-hidden />}>
                                    {t("sites:zones.archived")}
                                  </Badge>
                                ) : null}
                              </Group>
                            ) : null}
                            <Group gap="xs" wrap="nowrap" className="zone-row__actions">
                              {onAddChildren && !archived ? (
                                <Tooltip label={t("sites:zones.tooltips.addChildren")} withArrow openDelay={300}>
                                  <ActionIcon
                                    variant="light"
                                    aria-label={t("sites:zones.structure.addAria", { zone: plainLabel(zone) })}
                                    onClick={() => onAddChildren(zone)}
                                  >
                                    <IconPlus size={18} aria-hidden />
                                  </ActionIcon>
                                </Tooltip>
                              ) : null}
                              {onDuplicate && !archived ? (
                                <Tooltip label={t("sites:zones.tooltips.duplicate")} withArrow openDelay={300}>
                                  <ActionIcon
                                    variant="subtle"
                                    color="gray"
                                    aria-label={t("sites:zones.duplicate.aria", { zone: plainLabel(zone) })}
                                    onClick={() => onDuplicate(zone)}
                                  >
                                    <IconCopy size={18} aria-hidden />
                                  </ActionIcon>
                                </Tooltip>
                              ) : null}
                              {onAssign && !archived ? (
                                <Tooltip label={t("sites:zones.tooltips.assign")} withArrow openDelay={300}>
                                  <ActionIcon
                                    variant="light"
                                    aria-label={t("team:tasks.assignZone", { zone: plainLabel(zone) })}
                                    onClick={() => onAssign(zone)}
                                  >
                                    <IconUserPlus size={18} aria-hidden />
                                  </ActionIcon>
                                </Tooltip>
                              ) : null}
                              {canEdit && !archived ? (
                                <Tooltip label={t("sites:zones.tooltips.edit")} withArrow openDelay={300}>
                                  <ActionIcon
                                    variant="subtle"
                                    color="gray"
                                    aria-label={t("sites:zones.editAria", { zone: plainLabel(zone) })}
                                    onClick={() => onEdit(zone)}
                                  >
                                    <IconPencil size={18} aria-hidden />
                                  </ActionIcon>
                                </Tooltip>
                              ) : null}
                              {canArchive && !archived ? (
                                <Tooltip label={t("sites:zones.tooltips.archive")} withArrow openDelay={300}>
                                  <ActionIcon
                                    variant="subtle"
                                    color="gray"
                                    aria-label={t("sites:zones.archiveAria", { zone: plainLabel(zone) })}
                                    onClick={() => onArchive(zone)}
                                  >
                                    <IconArchive size={18} aria-hidden />
                                  </ActionIcon>
                                </Tooltip>
                              ) : null}
                              {onDelete ? (
                                <Tooltip label={t("sites:zones.tooltips.delete")} withArrow openDelay={300}>
                                  <ActionIcon
                                    variant="subtle"
                                    color="red"
                                    aria-label={t("sites:zones.delete.aria", { zone: plainLabel(zone) })}
                                    onClick={() => onDelete(zone)}
                                  >
                                    <IconTrash size={18} aria-hidden />
                                  </ActionIcon>
                                </Tooltip>
                              ) : null}
                              {canArchive && archived ? (
                                <Tooltip label={t("sites:zones.tooltips.restore")} withArrow openDelay={300}>
                                  <ActionIcon
                                    variant="subtle"
                                    color="gray"
                                    aria-label={t("sites:zones.restoreAria", { zone: plainLabel(zone) })}
                                    onClick={() => onRestore(zone)}
                                  >
                                    <IconArchiveOff size={18} aria-hidden />
                                  </ActionIcon>
                                </Tooltip>
                              ) : null}
                            </Group>
                          </div>
                          {(workersByZone?.get(zone.id) ?? []).map((worker) => {
                            const open = worker.status === "Planned" || worker.status === "InProgress";
                            return (
                              <div key={worker.taskId} className="zone-row__worker" data-status={worker.status}>
                                <Text size="sm">
                                  <bdi>{worker.workerName}</bdi>
                                  {" · "}
                                  <bdi>{pickLocalizedName({ name: worker.tradeNameFr, nameAr: worker.tradeNameAr }, language)}</bdi>
                                  {" · "}
                                  <QuantityText quantity={worker.quantity} />
                                  {" · "}
                                  <span className="zone-row__status">{t(`team:tasks.status.${worker.status}`)}</span>
                                  {worker.status === "InProgress" ? ` · ${t("team:tasks.percent", { value: worker.progress })}` : null}
                                </Text>
                                {worker.status === "InProgress" ? <Progress value={worker.progress} size="sm" mt={6} aria-hidden /> : null}
                                {open && (onProgress || onComplete) ? (
                                  <Group gap="xs" mt="xs">
                                    {onProgress ? (
                                      <Button
                                        variant="default"
                                        size="compact-sm"
                                        aria-label={t("team:tasks.actionLabel", { action: t("team:tasks.actions.progress"), number: worker.taskNumber })}
                                        onClick={() => onProgress(worker)}
                                      >
                                        {t("team:tasks.actions.progress")}
                                      </Button>
                                    ) : null}
                                    {onComplete ? (
                                      <Button
                                        variant="default"
                                        size="compact-sm"
                                        aria-label={t("team:tasks.actionLabel", { action: t("team:tasks.actions.complete"), number: worker.taskNumber })}
                                        onClick={() => onComplete(worker)}
                                      >
                                        {t("team:tasks.actions.complete")}
                                      </Button>
                                    ) : null}
                                  </Group>
                                ) : null}
                              </div>
                            );
                          })}
                        </li>
                      );
                    })}
                  </ul>
                  {rows.length > visibleCount ? (
                    <Group mt="md" gap="sm">
                      <Button variant="default" onClick={() => showMore(group.block)}>
                        {t("sites:zones.loadMore")}
                      </Button>
                      <Text size="sm" c="dimmed">
                        {t("sites:zones.shownOf", { shown: visibleCount, total: rows.length })}
                      </Text>
                    </Group>
                  ) : null}
                </div>
              ) : null}
            </div>
          </section>
        );
      })}
    </Stack>
  );
};
