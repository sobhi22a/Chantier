import type { CreateWorkTasksRequest, MeasureUnit, UpdateWorkTaskRequest, WorkTaskResponse } from "@chantier-frontend/api-core";

/** Unités proposées pour un travail (le serveur accepte tout le référentiel). */
export const WORK_UNITS: readonly MeasureUnit[] = ["m2", "ml", "m3", "u", "kg", "pj", "h", "ft"];

export interface TaskFormValues {
  tierId: string;
  tradeId: string;
  unit: MeasureUnit;
  zoneIds: string[];
  /** Quantité saisie par zone ; absente : la superficie de la zone est proposée (en m²). */
  quantities: Record<string, string>;
  plannedDate: string;
  done: boolean;
  completedOn: string;
  note: string;
}

export const emptyTaskFormValues = (today: string, zoneId?: string): TaskFormValues => ({
  tierId: "",
  tradeId: "",
  unit: "m2",
  zoneIds: zoneId ? [zoneId] : [],
  quantities: {},
  plannedDate: today,
  done: false,
  completedOn: today,
  note: "",
});

export const taskToFormValues = (task: WorkTaskResponse, today: string): TaskFormValues => ({
  tierId: task.tierId,
  tradeId: task.tradeId,
  unit: task.quantity.unit,
  zoneIds: [task.zone.zoneId],
  quantities: { [task.zone.zoneId]: toText(task.quantity.value) },
  plannedDate: task.plannedDate,
  done: task.completedOn !== null,
  completedOn: task.completedOn ?? today,
  note: task.note ?? "",
});

export const toText = (value: number): string => String(value).replace(".", ",");

/** Quantité affichée dans le champ d'une zone. */
export const quantityOf = (values: TaskFormValues, zoneId: string, area: number | null | undefined): string =>
  values.quantities[zoneId] ?? (values.unit === "m2" && area !== null && area !== undefined ? toText(area) : "");

const QUANTITY_PATTERN = /^\d{1,9}(?:[.,]\d{1,3})?$/;

/** `48,5` → 48.5 ; vide, nulle ou illisible : `null`. Le serveur reste juge. */
export const parseQuantity = (text: string): number | null => {
  const trimmed = text.trim();
  if (!QUANTITY_PATTERN.test(trimmed)) return null;
  const value = Number(trimmed.replace(",", "."));
  return value > 0 ? value : null;
};

export type TaskFormErrors = Partial<Record<"tierId" | "tradeId" | "zoneIds" | "plannedDate" | "completedOn", string>> & {
  quantities?: Record<string, string>;
};

/** Messages : clés de traduction. */
export const validateTaskForm = (values: TaskFormValues, areaOf: (zoneId: string) => number | null | undefined): TaskFormErrors => {
  const errors: TaskFormErrors = {};
  if (values.tierId === "") errors.tierId = "team:tasks.errors.worker";
  if (values.tradeId === "") errors.tradeId = "team:tasks.errors.trade";
  if (values.zoneIds.length === 0) errors.zoneIds = "team:tasks.errors.zones";
  if (values.plannedDate === "") errors.plannedDate = "team:tasks.errors.date";
  if (values.done && values.completedOn === "") errors.completedOn = "team:tasks.errors.date";
  const invalid = values.zoneIds.filter((zoneId) => parseQuantity(quantityOf(values, zoneId, areaOf(zoneId))) === null);
  if (invalid.length > 0) errors.quantities = Object.fromEntries(invalid.map((zoneId) => [zoneId, "team:tasks.errors.quantity"]));
  return errors;
};

export const toCreateTasksRequest = (
  values: TaskFormValues,
  clientIdOf: (zoneId: string) => string,
  areaOf: (zoneId: string) => number | null | undefined,
): CreateWorkTasksRequest => ({
  tierId: values.tierId,
  tradeId: values.tradeId,
  unit: values.unit,
  plannedDate: values.plannedDate,
  completedOn: values.done ? values.completedOn : null,
  note: values.note.trim() === "" ? null : values.note.trim(),
  lines: values.zoneIds.map((zoneId) => ({
    clientId: clientIdOf(zoneId),
    zoneId,
    quantity: parseQuantity(quantityOf(values, zoneId, areaOf(zoneId))) ?? 0,
  })),
});

export const toUpdateTaskRequest = (values: TaskFormValues, task: WorkTaskResponse): UpdateWorkTaskRequest => {
  const zoneId = values.zoneIds[0] ?? task.zone.zoneId;
  return {
    version: task.version,
    zoneId,
    tierId: values.tierId,
    tradeId: values.tradeId,
    unit: values.unit,
    quantity: parseQuantity(quantityOf(values, zoneId, null)) ?? 0,
    plannedDate: values.plannedDate,
    // La date de fin ne concerne qu'une tâche terminée.
    completedOn: task.status === "Done" ? values.completedOn : null,
    note: values.note.trim() === "" ? null : values.note.trim(),
  };
};
