import { Alert, Anchor, Button, Checkbox, Divider, Group, SimpleGrid, Stack } from "@mantine/core";
import {
  IconArchive,
  IconArchiveOff,
  IconArrowLeft,
  IconBuildingSkyscraper,
  IconChecklist,
  IconInfoCircle,
  IconLayoutGrid,
  IconPencil,
  IconPlus,
} from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import {
  isApiError,
  useApiErrorMessage,
  useSitesArchiveMutation,
  useSitesGetQuery,
  useSitesRestoreMutation,
  useWorkTasksZoneWorkersQuery,
  useZonesArchiveMutation,
  useZonesDeleteMutation,
  useZonesRestoreMutation,
  type ZoneResponse,
  type ZoneWorkerResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { formatZoneLabel, pickLocalizedName, useLanguage, useRoomTypeName } from "@chantier-frontend/i18n";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { BACK_OFFICE_ROUTES, siteWorkPath } from "../../../app/providers/router/navigationRoutes";
import { TaskCompleteModalContainer } from "../../works/containers/TaskCompleteModal.container";
import { TaskFormModalContainer } from "../../works/containers/TaskFormModal.container";
import { TaskProgressModalContainer } from "../../works/containers/TaskProgressModal.container";
import { AuditLine } from "../components/AuditLine.component";
import { SectionCard } from "../components/SectionCard.component";
import { SiteHero } from "../components/SiteHero.component";
import { SiteInfo } from "../components/SiteInfo.component";
import { ZonesByBlock } from "../components/ZonesByBlock.component";
import { SiteFormModalContainer } from "./SiteFormModal.container";
import { SiteMembersPanelContainer } from "./SiteMembersPanel.container";
import { SiteWorkersPanelContainer } from "./SiteWorkersPanel.container";
import { ZoneDuplicateModalContainer } from "./ZoneDuplicateModal.container";
import { ZoneFormModalContainer } from "./ZoneFormModal.container";
import { ZoneStructureModalContainer } from "./ZoneStructureModal.container";
import { ZonesPagesContainer } from "./ZonesPages.container";

import "../components/siteDetail.style.scss";

type Dialog =
  | { kind: "editSite" }
  | { kind: "archiveSite" }
  | { kind: "restoreSite" }
  | { kind: "addZone" }
  | { kind: "addBlock" }
  | { kind: "addChildren"; zone: ZoneResponse }
  | { kind: "duplicateZone"; zone: ZoneResponse }
  | { kind: "deleteZone"; zone: ZoneResponse }
  | { kind: "editZone"; zone: ZoneResponse }
  | { kind: "archiveZone"; zone: ZoneResponse }
  | { kind: "restoreZone"; zone: ZoneResponse }
  | { kind: "assignZone"; zone: ZoneResponse }
  | { kind: "taskProgress" | "taskComplete"; worker: ZoneWorkerResponse };

/**
 * Fiche d'un chantier : informations, zones par bloc, personnes affectées, traçabilité.
 * Les actions n'apparaissent que si l'utilisateur a la permission (jamais grisées) ; le serveur refuse de toute façon.
 */
export const SiteDetailContainer = ({ siteId }: { siteId: string }) => {
  const { t } = useTranslation(["sites", "common", "team"]);
  const { language } = useLanguage();
  const roomTypeName = useRoomTypeName();
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [dialog, setDialog] = useState<Dialog | null>(null);
  const [showArchivedZones, setShowArchivedZones] = useState(false);

  const { data: site, isLoading, isError, error, refetch } = useSitesGetQuery({ siteId });
  const canSeeMembers = can(PERMISSIONS_RESOURCES.SITE_MEMBERS, "View");
  const canSeeWorkers = can(PERMISSIONS_RESOURCES.SITE_TIERS, "View");

  const canSeeTasks = can(PERMISSIONS_RESOURCES.TASKS, "View");
  const { data: zoneWorkers } = useWorkTasksZoneWorkersQuery({ siteId }, { skip: !canSeeTasks || !site });

  const [archiveSite, archiveSiteState] = useSitesArchiveMutation();
  const [restoreSite, restoreSiteState] = useSitesRestoreMutation();
  const [archiveZone, archiveZoneState] = useZonesArchiveMutation();
  const [restoreZone, restoreZoneState] = useZonesRestoreMutation();
  const [deleteZone, deleteZoneState] = useZonesDeleteMutation();

  const closeDialog = () => setDialog(null);
  const zoneText = (zone: ZoneResponse): string => formatZoneLabel(zone, { roomTypeName, meter: t("common:units.meter") });

  const run = async (action: () => Promise<unknown>, successMessage: string) => {
    try {
      await action();
      showNotification({ type: "success", message: successMessage });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      closeDialog();
    }
  };

  if (isLoading) return <GenericLoaderComponent />;

  if (isError || !site) {
    // 404 : chantier absent ou non affecté, même réponse (CA-006.2). Pas de « Réessayer » : ça ne changerait rien.
    const notFound = isApiError(error) && error.status === 404;
    return (
      <Stack gap="md">
        <BackToList />
        <GenericErrorComponent {...describe(error)} onRetry={notFound ? undefined : () => void refetch()} />
      </Stack>
    );
  }

  const archived = site.archivedAt !== null;
  const siteName = pickLocalizedName(site, language);
  const canEditZones = !archived && can(PERMISSIONS_RESOURCES.ZONES, "Update");
  const canArchiveZones = !archived && can(PERMISSIONS_RESOURCES.ZONES, "Delete");
  const canAddZone = !archived && can(PERMISSIONS_RESOURCES.ZONES, "Create");
  const canAssignWork = !archived && can(PERMISSIONS_RESOURCES.TASKS, "Create");
  const canFollowWork = !archived && can(PERMISSIONS_RESOURCES.TASKS, "Update");
  const workersByZone = new Map<string, NonNullable<typeof zoneWorkers>["items"]>();
  for (const worker of zoneWorkers?.items ?? []) {
    workersByZone.set(worker.zoneId, [...(workersByZone.get(worker.zoneId) ?? []), worker]);
  }

  return (
    <Stack gap="lg">
      <title>{siteName}</title>
      <BackToList />

      <SiteHero
        site={site}
        actions={
          <>
            {canSeeTasks ? (
              <Button component={Link} to={siteWorkPath(siteId)} leftSection={<IconChecklist size={18} aria-hidden />}>
                {t("team:tasks.open")}
              </Button>
            ) : null}
            {!archived && can(PERMISSIONS_RESOURCES.SITES, "Update") ? (
              <Button variant="chrome" leftSection={<IconPencil size={18} aria-hidden />} onClick={() => setDialog({ kind: "editSite" })}>
                {t("common:actions.edit")}
              </Button>
            ) : null}
            {!archived && can(PERMISSIONS_RESOURCES.SITES, "Delete") ? (
              <Button variant="chrome" leftSection={<IconArchive size={18} aria-hidden />} onClick={() => setDialog({ kind: "archiveSite" })}>
                {t("common:actions.archive")}
              </Button>
            ) : null}
            {archived && can(PERMISSIONS_RESOURCES.SITES, "Delete") ? (
              <Button variant="chrome" leftSection={<IconArchiveOff size={18} aria-hidden />} onClick={() => setDialog({ kind: "restoreSite" })}>
                {t("common:actions.restore")}
              </Button>
            ) : null}
          </>
        }
      />

      {archived ? (
        <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
          {t("sites:detail.archivedBanner")}
        </Alert>
      ) : null}

      <SiteInfo site={site} />

      <SectionCard
        id="site-zones"
        title={t("sites:detail.sections.zones")}
        icon={<IconLayoutGrid size={20} stroke={1.7} aria-hidden />}
        actions={
          <Group>
            <Checkbox
              label={t("sites:zones.showArchived")}
              checked={showArchivedZones}
              onChange={(event) => setShowArchivedZones(event.currentTarget.checked)}
            />
            {canAddZone ? (
              <Button variant="default" leftSection={<IconBuildingSkyscraper size={18} aria-hidden />} onClick={() => setDialog({ kind: "addBlock" })}>
                {t("sites:zones.structure.createBlock")}
              </Button>
            ) : null}
            {canAddZone ? (
              <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setDialog({ kind: "addZone" })}>
                {t("sites:zones.add")}
              </Button>
            ) : null}
          </Group>
        }
      >
        <ZonesPagesContainer
          siteId={siteId}
          includeArchived={showArchivedZones}
          render={({ zones, isLoading: zonesLoading, error: zonesError, refetch: refetchZones }) => {
            if (zonesLoading) return <GenericLoaderComponent />;
            if (zonesError) return <GenericErrorComponent {...describe(zonesError)} onRetry={refetchZones} />;
            const knownBlocks = [...new Set(zones.map((zone) => zone.block))];
            return (
              <>
                {zones.length === 0 ? (
                  <GenericEmptyComponent message={t("sites:detail.noZones")} />
                ) : (
                  <ZonesByBlock
                    zones={zones}
                    canEdit={canEditZones}
                    canArchive={canArchiveZones}
                    onEdit={(zone) => setDialog({ kind: "editZone", zone })}
                    onArchive={(zone) => setDialog({ kind: "archiveZone", zone })}
                    onRestore={(zone) => setDialog({ kind: "restoreZone", zone })}
                    onAddChildren={canAddZone ? (zone) => setDialog({ kind: "addChildren", zone }) : undefined}
                    onDuplicate={canAddZone ? (zone) => setDialog({ kind: "duplicateZone", zone }) : undefined}
                    onDelete={canArchiveZones ? (zone) => setDialog({ kind: "deleteZone", zone }) : undefined}
                    workersByZone={canSeeTasks ? workersByZone : undefined}
                    onAssign={canAssignWork ? (zone) => setDialog({ kind: "assignZone", zone }) : undefined}
                    onProgress={canFollowWork ? (worker) => setDialog({ kind: "taskProgress", worker }) : undefined}
                    onComplete={canFollowWork ? (worker) => setDialog({ kind: "taskComplete", worker }) : undefined}
                  />
                )}
                {dialog?.kind === "addBlock" || dialog?.kind === "addChildren" ? (
                  <ZoneStructureModalContainer
                    siteId={siteId}
                    parent={dialog.kind === "addChildren" ? dialog.zone : undefined}
                    parentLabel={dialog.kind === "addChildren" ? zoneText(dialog.zone) : undefined}
                    onClose={closeDialog}
                  />
                ) : null}
                {dialog?.kind === "duplicateZone" ? (
                  <ZoneDuplicateModalContainer siteId={siteId} zone={dialog.zone} label={zoneText(dialog.zone)} onClose={closeDialog} />
                ) : null}
                {dialog?.kind === "addZone" || dialog?.kind === "editZone" ? (
                  <ZoneFormModalContainer
                    siteId={siteId}
                    zone={dialog.kind === "editZone" ? dialog.zone : undefined}
                    knownBlocks={knownBlocks}
                    onClose={closeDialog}
                  />
                ) : null}
              </>
            );
          }}
        />
      </SectionCard>

      {/* Montés seulement une fois le chantier chargé : un chantier introuvable n'a rien à lister. */}
      {canSeeMembers || canSeeWorkers ? (
        <SimpleGrid cols={{ base: 1, lg: canSeeMembers && canSeeWorkers ? 2 : 1 }} spacing="lg">
          {canSeeMembers ? <SiteMembersPanelContainer siteId={siteId} archived={archived} /> : null}
          {canSeeWorkers ? <SiteWorkersPanelContainer siteId={siteId} archived={archived} /> : null}
        </SimpleGrid>
      ) : null}

      <Divider />
      <AuditLine audit={site} />

      {dialog?.kind === "assignZone" ? (
        <TaskFormModalContainer siteId={siteId} initialZoneId={dialog.zone.id} onClose={closeDialog} />
      ) : null}

      {dialog?.kind === "taskProgress" ? (
        <TaskProgressModalContainer
          siteId={siteId}
          task={{ id: dialog.worker.taskId, number: dialog.worker.taskNumber, progress: dialog.worker.progress }}
          onClose={closeDialog}
        />
      ) : null}
      {dialog?.kind === "taskComplete" ? (
        <TaskCompleteModalContainer
          siteId={siteId}
          task={{ id: dialog.worker.taskId, number: dialog.worker.taskNumber }}
          onClose={closeDialog}
        />
      ) : null}

      {dialog?.kind === "editSite" ? (
        <SiteFormModalContainer site={site} onClose={closeDialog} onSaved={closeDialog} />
      ) : null}

      <GenericConfirmDialogComponent
        opened={dialog?.kind === "archiveSite"}
        danger
        title={t("sites:archive.confirmTitle")}
        message={t("sites:archive.confirmMessage")}
        confirmLabel={t("common:actions.archive")}
        loading={archiveSiteState.isLoading}
        onCancel={closeDialog}
        onConfirm={() => void run(() => archiveSite({ siteId }).unwrap(), t("sites:archive.done"))}
      />
      <GenericConfirmDialogComponent
        opened={dialog?.kind === "restoreSite"}
        title={t("sites:archive.restoreTitle")}
        message={t("sites:archive.restoreMessage")}
        confirmLabel={t("common:actions.restore")}
        loading={restoreSiteState.isLoading}
        onCancel={closeDialog}
        onConfirm={() => void run(() => restoreSite({ siteId }).unwrap(), t("sites:archive.restored"))}
      />
      <GenericConfirmDialogComponent
        opened={dialog?.kind === "archiveZone"}
        danger
        title={t("sites:zones.archiveConfirmTitle")}
        message={t("sites:zones.archiveConfirmMessage")}
        confirmLabel={t("common:actions.archive")}
        loading={archiveZoneState.isLoading}
        onCancel={closeDialog}
        onConfirm={() =>
          dialog?.kind === "archiveZone" &&
          void run(() => archiveZone({ siteId, zoneId: dialog.zone.id }).unwrap(), t("sites:zones.archivedDone"))
        }
      />
      <GenericConfirmDialogComponent
        opened={dialog?.kind === "deleteZone"}
        danger
        title={t("sites:zones.delete.title")}
        message={t("sites:zones.delete.message")}
        confirmLabel={t("common:actions.delete")}
        loading={deleteZoneState.isLoading}
        onCancel={closeDialog}
        onConfirm={() =>
          dialog?.kind === "deleteZone" && void run(() => deleteZone({ siteId, zoneId: dialog.zone.id }).unwrap(), t("sites:zones.delete.done"))
        }
      />
      <GenericConfirmDialogComponent
        opened={dialog?.kind === "restoreZone"}
        title={t("sites:zones.restoreConfirmTitle")}
        message={t("sites:zones.restoreConfirmMessage")}
        confirmLabel={t("common:actions.restore")}
        loading={restoreZoneState.isLoading}
        onCancel={closeDialog}
        onConfirm={() =>
          dialog?.kind === "restoreZone" &&
          void run(() => restoreZone({ siteId, zoneId: dialog.zone.id }).unwrap(), t("sites:zones.restoredDone"))
        }
      />
    </Stack>
  );
};

const BackToList = () => {
  const { t } = useTranslation("sites");
  return (
    <Anchor component={Link} to={BACK_OFFICE_ROUTES.SITES}>
      <Group gap={4} wrap="nowrap" component="span">
        <IconArrowLeft size={16} className="rtl-flip" aria-hidden />
        {t("detail.backToList")}
      </Group>
    </Anchor>
  );
};

