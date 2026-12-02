import { z } from "zod";

import type {
  CashBoxResponse,
  CashCategoryResponse,
  CashExpenseResponse,
  CreateCashExpenseRequest,
  CreateCashFundingRequest,
  CreateCashReturnRequest,
  DisputeCashFundingBody,
  ObservedCashReturnRequest,
  OpenCashBoxRequest,
  UpdateCashExpenseRequest,
} from "@chantier-frontend/api-core";
import { todayDateOnly } from "@chantier-frontend/i18n";

import { BENEFICIARY_MAX, dinarsText, NOTE_MAX, OTHER_REASON, parseDinars, PAYMENT_MODES, REFERENCE_MAX } from "./cashTypes";

const DATE_PATTERN = /^\d{4}-\d{2}-\d{2}$/;

// Les messages sont des clés de traduction (ADR 0007). Le serveur reste juge de chaque règle : ces contrôles évitent un aller-retour
// inutile (le client ne calcule jamais un solde, un statut ni un numéro).
const amountField = z
  .string()
  .superRefine((text, context) => {
    if (text.trim() === "") context.addIssue({ code: "custom", message: "cash:form.amountRequired" });
    else if (parseDinars(text) === null) context.addIssue({ code: "custom", message: "cash:form.amountInvalid" });
  });

const dateField = z
  .string()
  .regex(DATE_PATTERN, "cash:form.dateRequired")
  .nullable()
  .superRefine((value, context) => {
    if (value === null) context.addIssue({ code: "custom", message: "cash:form.dateRequired" });
    else if (value > todayDateOnly()) context.addIssue({ code: "custom", message: "cash:form.dateFuture" });
  });

const paymentModeField = z.enum(PAYMENT_MODES);
const noteField = z.string().max(NOTE_MAX, "cash:form.noteTooLong");

const nullIfEmpty = (value: string): string | null => (value.trim() === "" ? null : value.trim());

// ---------------------------------------------------------------- dépense

export type ProofMode = "photo" | "reason";

/** Catégorie choisie : elle décide de la personne payée et de la remarque obligatoires (listes du serveur). */
export const findCategory = (categories: readonly CashCategoryResponse[], categoryId: string): CashCategoryResponse | undefined =>
  categories.find((category) => category.id === categoryId);

export const expenseFormSchema = (categories: readonly CashCategoryResponse[]) =>
  z
    .object({
      mode: z.enum(["create", "edit"]),
      amount: amountField,
      date: dateField,
      categoryId: z.string(),
      tierId: z.string(),
      beneficiaryName: z.string().max(BENEFICIARY_MAX, "cash:form.beneficiaryTooLong"),
      note: noteField,
      proofMode: z.enum(["photo", "reason"]),
      noProofReasonCode: z.string(),
      /** Dépense qui a déjà des photos (correction) : la preuve est faite, le motif « sans reçu » ne s'applique plus. */
      hasPhotos: z.boolean(),
      photo: z.custom<File | null>(),
    })
    .superRefine((values, context) => {
      const issue = (path: string, message: string) => context.addIssue({ code: "custom", path: [path], message });
      const category = findCategory(categories, values.categoryId);

      if (values.categoryId === "") issue("categoryId", "cash:form.categoryRequired");
      if (category?.requiresPerson && values.tierId === "") issue("tierId", "cash:form.personRequired");
      if (category?.requiresNote && values.note.trim() === "") issue("note", "cash:form.noteRequired");

      if (values.hasPhotos) return;
      if (values.proofMode === "photo") {
        if (values.mode === "create" && !values.photo) issue("photo", "cash:form.photoRequired");
        return;
      }
      if (values.noProofReasonCode === "") issue("noProofReasonCode", "cash:form.reasonRequired");
      else if (values.noProofReasonCode === OTHER_REASON && values.note.trim() === "") issue("note", "cash:form.noteRequired");
    });

export type ExpenseFormValues = z.infer<ReturnType<typeof expenseFormSchema>>;

export const emptyExpenseFormValues = (defaults: Partial<ExpenseFormValues> = {}): ExpenseFormValues => ({
  mode: "create",
  amount: "",
  date: todayDateOnly(),
  categoryId: "",
  tierId: "",
  beneficiaryName: "",
  note: "",
  proofMode: "photo",
  noProofReasonCode: "",
  hasPhotos: false,
  photo: null,
  ...defaults,
});

/** Correction : toutes les valeurs de la dépense lue (le serveur remplace la dépense en entier). */
export const expenseToFormValues = (expense: CashExpenseResponse): ExpenseFormValues => ({
  mode: "edit",
  amount: dinarsText(expense.amount),
  date: expense.date,
  categoryId: expense.categoryId,
  tierId: expense.tierId ?? "",
  // Une personne choisie donne son nom à la dépense : le texte libre ne sert qu'aux autres catégories.
  beneficiaryName: expense.tierId ? "" : (expense.beneficiaryName ?? ""),
  note: expense.note ?? "",
  // Sans photo, la correction demande un motif « sans reçu » ; une photo s'ajoute depuis la fiche de la dépense.
  proofMode: expense.photoCount + expense.pendingPhotoCount === 0 ? "reason" : "photo",
  noProofReasonCode: expense.noProofReasonCode ?? "",
  hasPhotos: expense.photoCount + expense.pendingPhotoCount > 0,
  photo: null,
});

const expenseBody = (values: ExpenseFormValues, categories: readonly CashCategoryResponse[]) => {
  const category = findCategory(categories, values.categoryId);
  const withPerson = category?.requiresPerson === true;
  const hasProof = values.hasPhotos || values.proofMode === "photo";
  return {
    amount: parseDinars(values.amount) ?? 0,
    date: values.date,
    categoryId: values.categoryId,
    tierId: withPerson ? values.tierId : null,
    beneficiaryName: withPerson ? null : nullIfEmpty(values.beneficiaryName),
    note: nullIfEmpty(values.note),
    noProofReasonCode: hasProof ? null : values.noProofReasonCode,
    withPhoto: hasProof,
  };
};

/** Création : `clientId` posé à l'ouverture du formulaire (un double appui renvoie la même dépense, un seul numéro, CA-CAI-003.8). */
export const toCreateExpenseRequest = (
  values: ExpenseFormValues,
  categories: readonly CashCategoryResponse[],
  clientId: string,
): CreateCashExpenseRequest => ({ clientId, ...expenseBody(values, categories) });

export const toUpdateExpenseRequest = (
  values: ExpenseFormValues,
  categories: readonly CashCategoryResponse[],
  version: string,
): UpdateCashExpenseRequest => ({ version, ...expenseBody(values, categories) });

// ---------------------------------------------------------------- alimentation et ouverture

const transferShape = {
  amount: amountField,
  date: dateField,
  paymentMode: paymentModeField,
  reference: z.string().max(REFERENCE_MAX, "cash:form.referenceTooLong"),
  note: noteField,
};

export const fundingFormSchema = z.object(transferShape);
export type FundingFormValues = z.infer<typeof fundingFormSchema>;

export const emptyFundingFormValues = (): FundingFormValues => ({
  amount: "",
  date: todayDateOnly(),
  paymentMode: "Cash",
  reference: "",
  note: "",
});

export const toCreateFundingRequest = (values: FundingFormValues, clientId: string): CreateCashFundingRequest => ({
  clientId,
  amount: parseDinars(values.amount) ?? 0,
  date: values.date,
  paymentMode: values.paymentMode,
  reference: nullIfEmpty(values.reference),
  note: nullIfEmpty(values.note),
});

const thresholdField = z.string().superRefine((text, context) => {
  if (text.trim() !== "" && parseThreshold(text) === null) context.addIssue({ code: "custom", message: "cash:form.thresholdInvalid" });
});

/** Seuil « solde bas » : 0 ou plus, deux décimales au plus ; vide : aucun seuil. */
export const parseThreshold = (text: string): number | null => {
  const compact = text.replace(/[\s\u00A0]/g, "");
  return /^\d+(?:[.,]\d{1,2})?$/.test(compact) ? Number(compact.replace(",", ".")) : null;
};

export const openBoxFormSchema = z
  .object({
    holderUserId: z.string().min(1, "cash:form.holderRequired"),
    siteId: z.string().min(1, "cash:form.siteRequired"),
    threshold: thresholdField,
    ...transferShape,
  });
export type OpenBoxFormValues = z.infer<typeof openBoxFormSchema>;

export const emptyOpenBoxFormValues = (defaults: Partial<OpenBoxFormValues> = {}): OpenBoxFormValues => ({
  holderUserId: "",
  siteId: "",
  threshold: "",
  ...emptyFundingFormValues(),
  ...defaults,
});

export const toOpenBoxRequest = (values: OpenBoxFormValues, clientId: string): OpenCashBoxRequest => ({
  clientId,
  holderUserId: values.holderUserId,
  siteId: values.siteId,
  amount: parseDinars(values.amount) ?? 0,
  date: values.date,
  paymentMode: values.paymentMode,
  reference: nullIfEmpty(values.reference),
  note: nullIfEmpty(values.note),
  lowBalanceThreshold: values.threshold.trim() === "" ? null : parseThreshold(values.threshold),
});

// ---------------------------------------------------------------- seuil, contestation, annulations

export const thresholdFormSchema = z.object({ threshold: thresholdField });
export type ThresholdFormValues = z.infer<typeof thresholdFormSchema>;

export const thresholdToFormValues = (box: Pick<CashBoxResponse, "lowBalanceThreshold">): ThresholdFormValues => ({
  threshold: dinarsText(box.lowBalanceThreshold),
});

/** Motif de la liste du serveur ; « Autre » impose une remarque (CA-CAI-002.3, 006.3). */
export const reasonFormSchema = z
  .object({
    reasonCode: z.string().min(1, "cash:form.reasonRequired"),
    reasonNote: noteField,
    receivedAmount: z.string(),
    /** Contestation seulement : « Montant différent » exige le montant réellement reçu. */
    needsReceivedAmount: z.boolean(),
  })
  .superRefine((values, context) => {
    const issue = (path: string, message: string) => context.addIssue({ code: "custom", path: [path], message });
    if (values.reasonCode === OTHER_REASON && values.reasonNote.trim() === "") issue("reasonNote", "cash:form.noteRequired");
    if (values.needsReceivedAmount && values.reasonCode === "WrongAmount") {
      if (values.receivedAmount.trim() === "") issue("receivedAmount", "cash:form.receivedAmountRequired");
      else if (parseDinars(values.receivedAmount) === null) issue("receivedAmount", "cash:form.amountInvalid");
    }
  });
export type ReasonFormValues = z.infer<typeof reasonFormSchema>;

export const emptyReasonFormValues = (needsReceivedAmount = false): ReasonFormValues => ({
  reasonCode: "",
  reasonNote: "",
  receivedAmount: "",
  needsReceivedAmount,
});

export const toDisputeBody = (values: ReasonFormValues): DisputeCashFundingBody => ({
  reasonCode: values.reasonCode,
  reasonNote: nullIfEmpty(values.reasonNote),
  receivedAmount: values.reasonCode === "WrongAmount" ? parseDinars(values.receivedAmount) : null,
});

/** Annuler une alimentation : remarque libre obligatoire (≤ 200), pas de liste de motifs (contrat §1). */
export const noteOnlyFormSchema = z.object({
  reasonNote: z.string().trim().min(1, "cash:form.noteRequired").max(NOTE_MAX, "cash:form.noteTooLong"),
});
export type NoteOnlyFormValues = z.infer<typeof noteOnlyFormSchema>;

/** Rendre de l'argent (titulaire) : mêmes champs qu'une alimentation ; le serveur limite le montant au disponible de la caisse. */
export const toCreateReturnRequest = (values: FundingFormValues, clientId: string): CreateCashReturnRequest => ({
  clientId,
  amount: parseDinars(values.amount) ?? 0,
  date: values.date,
  paymentMode: values.paymentMode,
  reference: nullIfEmpty(values.reference),
  note: nullIfEmpty(values.note),
});

/** Restitution constatée par la direction : la remarque (obligatoire) dit pourquoi le chef n'a pas pu la saisir lui-même. */
export const toObservedReturnRequest = (values: FundingFormValues, clientId: string): ObservedCashReturnRequest => ({
  clientId,
  amount: parseDinars(values.amount) ?? 0,
  date: values.date,
  paymentMode: values.paymentMode,
  reference: nullIfEmpty(values.reference),
  reasonNote: values.note.trim(),
});
