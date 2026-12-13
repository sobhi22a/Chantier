import { Button, Group, Modal, Select, Stack, Text, TextInput } from "@mantine/core";
import { IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useSiteTiersListQuery,
  useWorkTasksAcceptMutation,
  useWorkTasksCancelMutation,
  useWorkTasksListQuery,
  useWorkTasksStartMutation,
  type WorkTaskResponse,
  type WorkTaskStatus,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { PagedFooter } from "../../../shared/components/PagedFooter";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { TasksTable, type TaskAction } from "../components/TasksTable.component";
import { TaskCompleteModalContainer } from "./TaskCompleteModal.container";
import { TaskFormModalContainer } from "./TaskFormModal.container";
import { TaskProgressModalContainer } from "./TaskProgressModal.container";
import { useZoneOptions } from "./useZoneOptions";

export const TASKS_PAGE_SIZE = 50;
const STATUSES: readonly WorkTaskStatus[] = ["Planned", "InProgress", "Done", "Accepted", "Cancelled"];

type Dialog = { kind: "create" } | { kind: TaskAction; task: WorkTaskResponse; stopping?: boolean };

/** Tâches d'un chantier : filtres dans l'URL (zone, ouvrier, statut, mois) et actions selon le statut. */
export const TasksContainer = ({ siteId, archived }: { siteId: string; archived: boolean }) => {
  const { t } = useTranslation(["team", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const { params, update, page } = useUrlFilters();
  const [dialog, setDialog] = useState<Dialog | null>(null);
  const [reason, setReason] = useState("");
  const [reasonError, setReasonError] = useState(false);
  const [start] = useWorkTasksStartMutation();
  const [accept, acceptState] = useWorkTasksAcceptMutation();
  const [cancel, cancelState] = useWorkTasksCancelMutation();

  const zoneId = params.get("zone");
  const tierId = params.get("worker");
  const status = STATUSES.find((candidate) => candidate === params.get("status"));
  const month = params.get("month");

  const { data, isLoading, isError, error, refetch } = useWorkTasksListQuery({
    siteId,
    zoneId: zoneId ?? undefined,
    tierId: tierId ?? undefined,
    taskStatus: status,
    month: month ?? undefined,
    page,
    pageSize: TASKS_PAGE_SIZE,
  });
  const { zones } = useZoneOptions(siteId);
  const { data: workers } = useSiteTiersListQuery({ siteId }, { skip: !can(PERMISSIONS_RESOURCES.SITE_TIERS, "View") });

  const rights = {
    update: !archived && can(PERMISSIONS_RESOURCES.TASKS, "Update"),
    approve: !archived && can("Tasks.Approve"),
  };
  const hasFilters = zoneId !== null || tierId !== null || status !== undefined || month !== null;
  const close = () => setDialog(null);

  const run = async (action: () => Promise<unknown>, successMessage: string) => {
    try {
      await action();
      showNotification({ type: "success", message: successMessage });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      close();
    }
  };

  const onAction = (action: TaskAction, task: WorkTaskResponse) => {
    if (action === "start") {
      void run(() => start({ siteId, taskId: task.id }).unwrap(), t("team:tasks.started"));
      return;
    }
    setReason("");
    setReasonError(false);
    // « Arrêter » demande un motif comme l'annulation ; « Retirer l'ouvrier » (pas commencée) se confirme sans motif.
    setDialog({ kind: action === "stop" ? "cancel" : action, task, stopping: action === "stop" });
  };

  const confirmRemove = (task: WorkTaskResponse) => {
    void run(
      () => cancel({ siteId, taskId: task.id, cancelTaskBody: { reason: t("team:tasks.removeReason") } }).unwrap(),
      t("team:tasks.removed"),
    );
  };

  const confirmCancel = (task: WorkTaskResponse) => {
    if (reason.trim() === "") {
      setReasonError(true);
      return;
    }
    void run(
      () => cancel({ siteId, taskId: task.id, cancelTaskBody: { reason: reason.trim() } }).unwrap(),
      t("team:tasks.cancelled"),
    );
  };

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Group align="flex-end" wrap="wrap">
          <Select
            label={t("team:tasks.filters.zone")}
            placeholder={t("team:tasks.filters.allZones")}
            clearable
            searchable
            data={zones.map(({ value, label }) => ({ value, label }))}
            value={zoneId}
            onChange={(value) => update({ zone: value })}
          />
          <Select
            label={t("team:tasks.filters.worker")}
            placeholder={t("team:tasks.filters.allWorkers")}
            clearable
            searchable
            data={(workers?.items ?? []).map((worker) => ({ value: worker.tierId, label: worker.fullName }))}
            value={tierId}
            onChange={(value) => update({ worker: value })}
          />
          <Select
            label={t("team:tasks.filters.status")}
            placeholder={t("team:tasks.filters.allStatuses")}
            clearable
            data={STATUSES.map((candidate) => ({ value: candidate, label: t(`team:tasks.status.${candidate}`) }))}
            value={status ?? null}
            onChange={(value) => update({ status: value })}
          />
          {hasFilters ? (
            <Button variant="default" onClick={() => update({ zone: null, worker: null, status: null, month: null })}>
              {t("team:filters.reset")}
            </Button>
          ) : null}
        </Group>
        {!archived && can(PERMISSIONS_RESOURCES.TASKS, "Create") ? (
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setDialog({ kind: "create" })}>
            {t("team:tasks.create")}
          </Button>
        ) : null}
      </Group>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.items.length === 0 ? (
        <GenericEmptyComponent message={hasFilters ? t("team:tasks.noResults") : t("team:tasks.empty")} />
      ) : null}
      {data && data.items.length > 0 ? (
        <>
          <TasksTable tasks={data.items} rights={rights} onAction={onAction} />
          <PagedFooter
            totalCount={data.totalCount}
            pageSize={data.pageSize}
            page={page}
            onChange={(value) => update({ page: value > 1 ? String(value) : null })}
          />
        </>
      ) : null}

      {dialog?.kind === "create" ? (
        <TaskFormModalContainer siteId={siteId} initialZoneId={zoneId ?? undefined} onClose={close} />
      ) : null}
      {dialog?.kind === "edit" ? <TaskFormModalContainer siteId={siteId} task={dialog.task} onClose={close} /> : null}

      {dialog?.kind === "complete" ? <TaskCompleteModalContainer siteId={siteId} task={dialog.task} onClose={close} /> : null}
      {dialog?.kind === "progress" ? <TaskProgressModalContainer siteId={siteId} task={dialog.task} onClose={close} /> : null}

      {dialog?.kind === "remove" ? (
        <Modal opened onClose={close} title={t("team:tasks.removeTitle", { name: dialog.task.workerName })}>
          <Stack gap="md">
            <Text>{t("team:tasks.removeMessage", { number: dialog.task.number })}</Text>
            <Group justify="flex-end">
              <Button variant="default" onClick={close}>
                {t("common:actions.close")}
              </Button>
              <Button color="red" loading={cancelState.isLoading} onClick={() => confirmRemove(dialog.task)}>
                {t("team:tasks.actions.remove")}
              </Button>
            </Group>
          </Stack>
        </Modal>
      ) : null}

      {dialog?.kind === "cancel" ? (
        <Modal opened onClose={close} title={t(dialog.stopping ? "team:tasks.stopTitle" : "team:tasks.cancelTitle", { number: dialog.task.number })}>
          <Stack gap="md">
            <TextInput
              label={t("team:tasks.cancelReason")}
              description={t("team:tasks.cancelHelp")}
              required
              maxLength={200}
              value={reason}
              error={reasonError ? t("team:tasks.errors.reason") : undefined}
              onChange={(event) => {
                setReason(event.currentTarget.value);
                setReasonError(false);
              }}
            />
            <Group justify="flex-end">
              <Button variant="default" onClick={close}>
                {t("common:actions.close")}
              </Button>
              <Button color="red" loading={cancelState.isLoading} onClick={() => confirmCancel(dialog.task)}>
                {t(dialog.stopping ? "team:tasks.actions.stop" : "team:tasks.cancelConfirm")}
              </Button>
            </Group>
          </Stack>
        </Modal>
      ) : null}

      <GenericConfirmDialogComponent
        opened={dialog?.kind === "accept"}
        title={t("team:tasks.acceptTitle")}
        message={t("team:tasks.acceptMessage", { number: dialog?.kind === "accept" ? dialog.task.number : "" })}
        confirmLabel={t("team:tasks.actions.accept")}
        loading={acceptState.isLoading}
        onCancel={close}
        onConfirm={() =>
          dialog?.kind === "accept" && void run(() => accept({ siteId, taskId: dialog.task.id }).unwrap(), t("team:tasks.accepted"))
        }
      />
    </Stack>
  );
};
