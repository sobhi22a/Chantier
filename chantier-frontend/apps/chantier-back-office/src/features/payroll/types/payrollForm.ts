import type {
  MeasureUnit,
  PayMode,
  PayrollTaskResponse,
  SetTierPayRequest,
  TaskPaymentBody,
  TierPayResponse,
} from "@chantier-frontend/api-core";

const AMOUNT_PATTERN = /^\d{1,9}(?:[.,]\d{1,2})?$/;

/** `52 000,50` → 52000.5 ; illisible : `null`. Le serveur reste juge. */
export const parseAmount = (text: string): number | null => {
  const compact = text.replace(/\s/g, "");
  return AMOUNT_PATTERN.test(compact) ? Number(compact.replace(",", ".")) : null;
};

/** Champ facultatif (prime, retenue) : vide = 0. */
export const parseOptionalAmount = (text: string): number | null => (text.trim() === "" ? 0 : parseAmount(text));

/** Jours d'absence : 0 à 26, une décimale ; vide = 0. */
export const parseDays = (text: string): number | null => {
  const value = parseOptionalAmount(text);
  return value !== null && value <= 26 && Math.round(value * 10) === value * 10 ? value : null;
};

export const amountText = (value: number | null | undefined): string =>
  value === null || value === undefined || value === 0 ? "" : String(value).replace(".", ",");

export interface RateRow {
  /** Identifiant d'affichage. */
  key: string;
  tradeId: string;
  unit: MeasureUnit;
  price: string;
}

export interface TierPayFormValues {
  mode: PayMode;
  monthlySalary: string;
  taskPayFrom: string;
  rates: RateRow[];
}

export const rateKey = (tradeId: string, unit: MeasureUnit) => `${tradeId}:${unit}`;

/** Les travaux sans prix sont proposés en lignes vides, à remplir. */
export const settingsToForm = (settings: TierPayResponse, firstOfMonth: string): TierPayFormValues => ({
  mode: settings.mode ?? "Monthly",
  monthlySalary: amountText(settings.monthlySalary),
  taskPayFrom: settings.taskPayFrom ?? firstOfMonth,
  rates: [
    ...settings.rates.map((rate) => ({ key: rateKey(rate.tradeId, rate.unit), tradeId: rate.tradeId, unit: rate.unit, price: amountText(rate.unitPrice) })),
    ...settings.missingRates.map((rate) => ({ key: rateKey(rate.tradeId, rate.unit), tradeId: rate.tradeId, unit: rate.unit, price: "" })),
  ],
});

export type TierPayErrors = { monthlySalary?: string; taskPayFrom?: string; rates?: string; prices?: Record<string, string> };

/** Messages : clés de traduction. Une ligne sans prix n'est pas enregistrée. */
export const validateTierPay = (values: TierPayFormValues): TierPayErrors => {
  const errors: TierPayErrors = {};
  if (values.mode === "Monthly") {
    if (!parseAmount(values.monthlySalary)) errors.monthlySalary = "team:payroll.errors.salary";
    return errors;
  }
  if (values.taskPayFrom === "") errors.taskPayFrom = "team:tasks.errors.date";
  const filled = values.rates.filter((rate) => rate.price.trim() !== "");
  const invalid = filled.filter((rate) => !parseAmount(rate.price) || rate.tradeId === "");
  if (invalid.length > 0) errors.prices = Object.fromEntries(invalid.map((rate) => [rate.key, "team:payroll.errors.price"]));
  if (new Set(filled.map((rate) => rateKey(rate.tradeId, rate.unit))).size !== filled.length) errors.rates = "team:payroll.errors.duplicate";
  return errors;
};

export const toSettingsRequest = (values: TierPayFormValues, version: string | null): SetTierPayRequest => ({
  version,
  mode: values.mode,
  monthlySalary: values.mode === "Monthly" ? parseAmount(values.monthlySalary) : null,
  taskPayFrom: values.mode === "PerTask" ? values.taskPayFrom : null,
  rates:
    values.mode === "PerTask"
      ? values.rates
          .filter((rate) => rate.price.trim() !== "")
          .map((rate) => ({ tradeId: rate.tradeId, unit: rate.unit, unitPrice: parseAmount(rate.price) ?? 0 }))
      : [],
});

/** Saisie d'une tâche dans « Régler la paie ». */
export interface TaskChoice {
  selected: boolean;
  /** Prix d'une unité (DZD). */
  price: string;
  /** Avancement de la tâche, en %. */
  progress: string;
  /** Part du salaire de la tâche à payer sur la fiche du mois, en %. */
  percent: string;
}

export type TaskChoices = Record<string, TaskChoice>;

/** `40` → 40 ; hors de 0 à 100 ou illisible : `null`. */
export const parsePercent = (text: string): number | null => (/^(100|\d{1,2})$/.test(text.trim()) ? Number(text.trim()) : null);

/** Part encore disponible : l'avancement moins ce qui est sur d'autres fiches. */
export const availablePercent = (progress: number, otherPercent: number) => Math.max(progress - otherPercent, 0);

/** Les tâches déjà sur la fiche du mois sont cochées, avec leurs valeurs. */
export const tasksToChoices = (tasks: PayrollTaskResponse[]): TaskChoices =>
  Object.fromEntries(
    tasks.map((task) => [
      task.taskId,
      {
        selected: task.onPayslip !== null,
        price: amountText(task.onPayslip?.unitPrice ?? task.suggestedUnitPrice),
        progress: String(task.progress),
        percent: String(task.onPayslip?.percent ?? availablePercent(task.progress, task.otherPercent)),
      },
    ]),
  );

export type TaskChoiceErrors = Record<string, { price?: boolean; progress?: boolean; percent?: number }>;

/** `percent` : la plus grande part permise. Le serveur reste juge. */
export const validateTaskChoices = (tasks: PayrollTaskResponse[], choices: TaskChoices): TaskChoiceErrors => {
  const errors: TaskChoiceErrors = {};
  for (const task of tasks) {
    const choice = choices[task.taskId];
    if (!choice?.selected) continue;
    const found: TaskChoiceErrors[string] = {};
    const progress = parsePercent(choice.progress);
    if (!parseAmount(choice.price)) found.price = true;
    if (progress === null) found.progress = true;
    else {
      const percent = parsePercent(choice.percent);
      const most = availablePercent(progress, task.otherPercent);
      if (percent === null || percent < 1 || percent > most) found.percent = most;
    }
    if (Object.keys(found).length > 0) errors[task.taskId] = found;
  }
  return errors;
};

/** Les tâches cochées ; l'avancement n'est envoyé que s'il a changé. */
export const toTaskPayments = (tasks: PayrollTaskResponse[], choices: TaskChoices): TaskPaymentBody[] =>
  tasks
    .filter((task) => choices[task.taskId]?.selected)
    .map((task) => {
      const choice = choices[task.taskId];
      const progress = parsePercent(choice.progress);
      return {
        taskId: task.taskId,
        unitPrice: parseAmount(choice.price) ?? 0,
        progress: progress === task.progress ? null : progress,
        percent: parsePercent(choice.percent) ?? 0,
      };
    });
