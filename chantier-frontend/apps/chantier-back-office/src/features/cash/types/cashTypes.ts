import type {
  CashBoxMark,
  CashBoxResponse,
  CashExpenseMark,
  CashExpenseStatus,
  CashTransferStatus,
} from "@chantier-frontend/api-core";
import { pickLocalizedName, type Language } from "@chantier-frontend/i18n";

/** Plus grand montant d'une ligne (garde technique du serveur : les sommes tiennent dans `decimal(18,2)`). */
export const MAX_AMOUNT = 999_999_999_999.99;

/** Lignes du journal d'une caisse par page ; la direction et le titulaire lisent le même (CA-CAI-007.7). */
export const LEDGER_PAGE_SIZE = 20;

/** Chefs par page sur l'écran « Caisses par chef » (CA-CAI-008.8). */
export const HOLDERS_PAGE_SIZE = 20;

/** Photos et fichiers : un justificatif est toujours un JPEG (H-ARCH-CAI-07). */
export const DEFAULT_MAX_PHOTO_BYTES = 5_242_880;
export const DEFAULT_MAX_PHOTOS = 5;
export const NOTE_MAX = 200;
export const BENEFICIARY_MAX = 100;
export const REFERENCE_MAX = 50;
export const OTHER_REASON = "Other";

export const PAYMENT_MODES = ["Cash", "Cheque", "BankTransfer"] as const;

/** Montant saisi en dinars : jamais de centimes (« 5 000 » et non « 500 000 »), deux décimales au plus, virgule ou point. */
const AMOUNT_PATTERN = /^\d+(?:[.,]\d{1,2})?$/;

/** `12 500,50` ou `12500.5` → 12500.5. Vide, nul, négatif, trois décimales ou trop grand : `null` (le serveur reste juge). */
export const parseDinars = (text: string): number | null => {
  const compact = text.replace(/[\s\u00A0]/g, "");
  if (!AMOUNT_PATTERN.test(compact)) return null;
  const value = Number(compact.replace(",", "."));
  return value > 0 && value <= MAX_AMOUNT ? value : null;
};

/** Montant reçu du serveur → texte de champ (`12500.5` → `12500,5`). */
export const dinarsText = (value: number | null | undefined): string => (value === null || value === undefined ? "" : String(value).replace(".", ","));

/** `CH-ECO-UV18 · École UV18` : code du chantier (lu de gauche à droite) et nom dans la langue de l'écran. */
export const siteLabel = (box: Pick<CashBoxResponse, "siteCode" | "siteName" | "siteNameAr">, language: Language): string =>
  `${box.siteCode} · ${pickLocalizedName({ name: box.siteName, nameAr: box.siteNameAr }, language)}`;

/** Statuts qu'un journal peut porter (`status` y est une chaîne libre : un transfert ou une dépense selon la ligne). */
export const LEDGER_STATUSES = ["Submitted", "NeedsInfo", "Approved", "Rejected", "Cancelled", "AwaitingConfirmation", "Confirmed", "Disputed"] as const;
export type LedgerStatus = (typeof LEDGER_STATUSES)[number];

export const isLedgerStatus = (value: string | null): value is LedgerStatus => LEDGER_STATUSES.some((status) => status === value);

export const TRANSFER_STATUSES: readonly CashTransferStatus[] = ["AwaitingConfirmation", "Confirmed", "Disputed", "Cancelled"];
export const EXPENSE_STATUSES: readonly CashExpenseStatus[] = ["Submitted", "NeedsInfo", "Approved", "Rejected", "Cancelled"];

export const isTransferStatus = (value: string): value is CashTransferStatus => TRANSFER_STATUSES.some((status) => status === value);
export const isExpenseStatus = (value: string): value is CashExpenseStatus => EXPENSE_STATUSES.some((status) => status === value);

/** Une dépense se corrige et s'annule tant qu'elle n'est ni contrôlée ni annulée (CA-CAI-006.1, 006.4). */
export const isExpenseEditable = (status: CashExpenseStatus): boolean => status === "Submitted" || status === "NeedsInfo";

/** Une photo se retire tant que la dépense est modifiable ; elle s'ajoute aussi à une dépense approuvée (CA-CAI-004.4). */
export const canAddPhoto = (status: CashExpenseStatus): boolean => status === "Submitted" || status === "NeedsInfo" || status === "Approved";

/** Une alimentation non confirmée peut être annulée par la direction (À confirmer ou Contestée). */
export const isFundingCancellable = (status: CashTransferStatus): boolean => status === "AwaitingConfirmation" || status === "Disputed";

export const BOX_MARKS: readonly CashBoxMark[] = ["Negative", "Overdraft", "LowBalance", "PendingConfirmation", "HolderDisabled"];
export const EXPENSE_MARKS: readonly CashExpenseMark[] = ["Overdraft", "NoProof", "PhotoPending", "LargeAmount", "PossibleDuplicate", "Old"];

/** Titulaire d'une caisse : le droit `CashBoxes.Use` et le compte qui la détient (une autre caisse est « introuvable »). */
export const isHolderOf = (box: Pick<CashBoxResponse, "holderUserId">, userId: string | null, canUse: boolean): boolean =>
  canUse && userId !== null && box.holderUserId === userId;

/** Jour (AAAA-MM-JJ) situé `days` jours avant `day` : sert seulement à l'avertissement « Plus de 7 jours » (le serveur pose la marque). */
export const dateDaysBefore = (day: string, days: number): string => {
  const [year, month, date] = day.split("-").map(Number);
  return new Date(Date.UTC(year ?? 1970, (month ?? 1) - 1, (date ?? 1) - days)).toISOString().slice(0, 10);
};
