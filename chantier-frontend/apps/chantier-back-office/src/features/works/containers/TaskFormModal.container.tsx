import { Alert, Button, Checkbox, Group, Modal, MultiSelect, Select, Stack, Text, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { IconInfoCircle } from "@tabler/icons-react";
import { useRef, useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import {
  useWorkTasksCreateMutation,
  useWorkTasksUpdateMutation,
  type WorkTaskResponse,
} from "@chantier-frontend/api-core";
import { formatNumber, pickLocalizedName, todayDateOnly, useLanguage, useQuantityFormatter, useSelectableUnits } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import {
  emptyTaskFormValues,
  quantityOf,
  taskToFormValues,
  toCreateTasksRequest,
  toUpdateTaskRequest,
  validateTaskForm,
  WORK_UNITS,
  type TaskFormErrors,
  type TaskFormValues,
} from "../types/taskForm";
import { useWorkerChoice } from "./useWorkerChoice";
import { useZoneOptions } from "./useZoneOptions";

export interface TaskFormModalContainerProps {
  siteId: string;
  /** Tâche à modifier ; absente pour une création. */
  task?: WorkTaskResponse;
  /** Zone proposée à la création. */
  initialZoneId?: string;
  onClose: () => void;
}

/**
 * Confier un travail : un ouvrier de la liste (affecté au chantier s'il ne l'est pas encore), un de ses métiers, une ou
 * plusieurs zones (une tâche par zone, la superficie proposée comme quantité en m²). La modification porte sur une seule tâche
 * (avec `version`).
 */
export const TaskFormModalContainer = ({ siteId, task, initialZoneId, onClose }: TaskFormModalContainerProps) => {
  const { t } = useTranslation(["team", "common", "errors"]);
  const { language } = useLanguage();
  const { unitName } = useQuantityFormatter();
  const selectable = useSelectableUnits();
  const { showNotification } = useNotifications();
  const [edited, setEdited] = useState(task);
  const [values, setValues] = useState<TaskFormValues>(() =>
    task ? taskToFormValues(task, todayDateOnly()) : emptyTaskFormValues(todayDateOnly(), initialZoneId),
  );
  const [errors, setErrors] = useState<TaskFormErrors>({});
  const [submitError, setSubmitError] = useState<unknown>(null);
  // Un identifiant par zone, gardé tant que le formulaire est ouvert : un double appui ne crée rien de plus.
  const clientIds = useRef(new Map<string, string>());
  const [createTasks, createState] = useWorkTasksCreateMutation();
  const [updateTask, updateState] = useWorkTasksUpdateMutation();
  const isSaving = createState.isLoading || updateState.isLoading;

  // Une tâche garde sa personne, même retirée du chantier depuis.
  const workers = useWorkerChoice(
    siteId,
    values.tierId,
    edited ? { tierId: edited.tierId, fullName: edited.workerName, trades: [] } : undefined,
  );
  const { zones, directory } = useZoneOptions(siteId);

  const toOption = (worker: { tierId: string; fullName: string }) => ({ value: worker.tierId, label: worker.fullName });
  const siteOptions = workers.siteWorkers.map(toOption);
  const otherOptions = workers.otherWorkers.map(toOption);
  const workerOptions = workers.canPick
    ? [
        { group: t("team:tasks.fields.siteWorkers"), items: siteOptions },
        { group: t("team:tasks.fields.otherWorkers"), items: otherOptions },
      ].filter((group) => group.items.length > 0)
    : siteOptions;

  const tradesOf = (tierId: string) =>
    (workers.find(tierId)?.trades ?? []).map((trade) => ({
      value: trade.tradeId,
      label: pickLocalizedName({ name: trade.nameFr, nameAr: trade.nameAr }, language),
    }));
  const tradeOptions = tradesOf(values.tierId);
  if (edited && values.tierId === edited.tierId && !tradeOptions.some((option) => option.value === edited.tradeId)) {
    tradeOptions.push({ value: edited.tradeId, label: pickLocalizedName({ name: edited.tradeNameFr, nameAr: edited.tradeNameAr }, language) });
  }

  // Une zone archivée n'est plus proposée, sauf celle que la tâche porte déjà.
  const zoneOptions = zones
    .filter((option) => option.zone.archivedAt === null || option.value === edited?.zone.zoneId)
    .map(({ value, label }) => ({ value, label }));
  const zoneLabel = (zoneId: string) => zones.find((option) => option.value === zoneId)?.label ?? "";
  const areaOf = (zoneId: string) => directory[zoneId]?.area;

  const change = (changes: Partial<TaskFormValues>) => {
    setValues((previous) => ({ ...previous, ...changes }));
    setErrors({});
  };
  const message = (key: string | undefined) => (key ? t(key as "team:tasks.errors.zones") : undefined);

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSaving) return;
    const found = validateTaskForm(values, areaOf);
    setErrors(found);
    if (Object.keys(found).length > 0) return;
    setSubmitError(null);
    const clientIdOf = (zoneId: string) => {
      const known = clientIds.current.get(zoneId);
      if (known) return known;
      const created = crypto.randomUUID();
      clientIds.current.set(zoneId, created);
      return created;
    };
    try {
      if (edited) {
        await updateTask({ siteId, taskId: edited.id, updateWorkTaskRequest: toUpdateTaskRequest(values, edited) }).unwrap();
        showNotification({ type: "success", message: t("team:tasks.updated") });
      } else {
        const result = await createTasks({ siteId, createWorkTasksRequest: toCreateTasksRequest(values, clientIdOf, areaOf) }).unwrap();
        showNotification({ type: "success", message: t("team:tasks.created", { count: result.items.length }) });
      }
      onClose();
    } catch (error) {
      setSubmitError(error);
    }
  };

  const showCompletion = edited ? edited.status === "Done" : values.done;

  return (
    <Modal opened size="lg" onClose={onClose} title={edited ? t("team:tasks.editTitle", { number: edited.number }) : t("team:tasks.createTitle")}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<WorkTaskResponse>
            error={submitError}
            generalTitle={t("team:tasks.generalError")}
            conflict={{
              title: t("team:tasks.conflictTitle"),
              message: (current) => t("team:tasks.conflictMessage", { name: current.updatedByName ?? "—" }),
              reloadLabel: t("common:actions.reload"),
              onReload: (current) => {
                setEdited(current);
                setValues(taskToFormValues(current, todayDateOnly()));
                setSubmitError(null);
              },
            }}
          />
          {workers.isEmpty ? (
            <Alert color="orange" variant="light" icon={<IconInfoCircle aria-hidden />}>
              {t(workers.canPick ? "team:tasks.noWorkersAtAll" : "team:tasks.noWorkers")}
            </Alert>
          ) : null}

          <Select
            label={t("team:tasks.fields.worker")}
            placeholder={t("team:tasks.fields.workerPlaceholder")}
            required
            searchable
            nothingFoundMessage={t("team:site.nothing")}
            description={workers.willBeAssigned ? t("team:tasks.fields.willBeAssigned") : undefined}
            data={workerOptions}
            // La liste est déjà filtrée par la recherche.
            filter={({ options }) => options}
            searchValue={workers.search}
            onSearchChange={workers.setSearch}
            value={values.tierId === "" ? null : values.tierId}
            onChange={(value) => {
              workers.select(value ?? "");
              const trades = tradesOf(value ?? "");
              // Un seul métier : il est choisi d'office.
              change({ tierId: value ?? "", tradeId: trades.length === 1 ? (trades[0]?.value ?? "") : "" });
            }}
            error={message(errors.tierId)}
          />
          <Select
            label={t("team:tasks.fields.trade")}
            required
            data={tradeOptions}
            value={values.tradeId === "" ? null : values.tradeId}
            onChange={(value) => change({ tradeId: value ?? "" })}
            error={message(errors.tradeId)}
          />
          <Select
            label={t("team:tasks.fields.unit")}
            required
            allowDeselect={false}
            data={selectable(WORK_UNITS, [values.unit]).map((unit) => ({ value: unit, label: unitName(unit) }))}
            value={values.unit}
            // Les quantités saisies dans une autre unité n'ont plus de sens.
            onChange={(value) => change({ unit: (value ?? "m2") as TaskFormValues["unit"], quantities: {} })}
          />
          {edited ? (
            <Select
              label={t("team:tasks.fields.zone")}
              required
              searchable
              allowDeselect={false}
              data={zoneOptions}
              value={values.zoneIds[0] ?? null}
              onChange={(value) => {
                if (!value) return;
                const current = quantityOf(values, values.zoneIds[0] ?? "", null);
                change({ zoneIds: [value], quantities: { [value]: current } });
              }}
              error={message(errors.zoneIds)}
            />
          ) : (
            <MultiSelect
              label={t("team:tasks.fields.zones")}
              nothingFoundMessage={t("team:tasks.fields.zonesNothing")}
              required
              searchable
              data={zoneOptions}
              value={values.zoneIds}
              onChange={(zoneIds) => change({ zoneIds })}
              error={message(errors.zoneIds)}
            />
          )}

          {values.zoneIds.map((zoneId) => {
            const area = areaOf(zoneId);
            return (
              <TextInput
                key={zoneId}
                label={t("team:tasks.fields.quantity", { zone: zoneLabel(zoneId) })}
                description={area !== null && area !== undefined ? t("team:tasks.fields.area", { area: formatNumber(area) }) : undefined}
                required
                inputMode="decimal"
                dir="ltr"
                rightSection={<Text size="sm">{t(`common:measureUnits.${values.unit}`, { count: 2 })}</Text>}
                rightSectionWidth={64}
                value={quantityOf(values, zoneId, area)}
                onChange={(event) => {
                  const text = event.currentTarget.value;
                  change({ quantities: { ...values.quantities, [zoneId]: text } });
                }}
                error={message(errors.quantities?.[zoneId])}
              />
            );
          })}

          <DatePickerInput
            label={t("team:tasks.fields.plannedDate")}
            required
            valueFormat="DD/MM/YYYY"
            value={values.plannedDate || null}
            onChange={(value) => change({ plannedDate: value ?? "" })}
            error={message(errors.plannedDate)}
          />
          {edited ? null : (
            <Checkbox
              label={t("team:tasks.fields.done")}
              checked={values.done}
              onChange={(event) => change({ done: event.currentTarget.checked })}
            />
          )}
          {showCompletion ? (
            <DatePickerInput
              label={t("team:tasks.fields.completedOn")}
              required
              maxDate={todayDateOnly()}
              valueFormat="DD/MM/YYYY"
              value={values.completedOn || null}
              onChange={(value) => change({ completedOn: value ?? "" })}
              error={message(errors.completedOn)}
            />
          ) : null}
          <TextInput
            label={t("team:tasks.fields.note")}
            maxLength={200}
            value={values.note}
            onChange={(event) => change({ note: event.currentTarget.value })}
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
