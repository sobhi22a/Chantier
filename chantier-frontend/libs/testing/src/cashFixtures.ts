import type {
  CashBoxDetailResponse,
  CashBoxResponse,
  CashCategoryResponse,
  CashExpenseDetailResponse,
  CashExpenseResponse,
  CashHolderResponse,
  CashLedgerLine,
  CashSettingsResponse,
  CashTransferResponse,
} from "@chantier-frontend/api-core";

import { SITE_OL40_ID, SITE_UV18_ID } from "./fixtures";

// Données entièrement fictives (docs/metier/caisse-chef-chantier.md, §1 : K1 `CH-ECO-UV18 / CAI-001`, K2 `CH-LOG-OL40 / CAI-001`).

/** Compte `chef2.dev` : à passer à `mockSession("ChefChantier", { id: CHEF2_ID })` pour qu'il soit le titulaire des caisses fictives. */
export const CHEF2_ID = "00000000-0000-7000-8000-0000000000c2";
export const DIRECTION_ID = "00000000-0000-7000-8000-0000000000d0";
export const CHEF2_NAME = "Karim Z.";
export const BOX_K1_ID = "00000000-0000-7000-8000-000000000c01";
export const BOX_K2_ID = "00000000-0000-7000-8000-000000000c02";
export const EXPENSE_DEC002_ID = "00000000-0000-7000-8000-000000000d02";
export const FUNDING_ALM002_ID = "00000000-0000-7000-8000-000000000e02";
export const CATEGORY_MATERIALS_ID = "00000000-0000-7000-8000-0000000000c1";
export const CATEGORY_TRANSPORT_ID = "00000000-0000-7000-8000-0000000000c2";
export const CATEGORY_ADVANCE_ID = "00000000-0000-7000-8000-0000000000c3";
export const CATEGORY_MISC_ID = "00000000-0000-7000-8000-0000000000c4";
export const CASH_PHOTO_ID = "00000000-0000-7000-8000-000000000f01";

/** K1 après la ligne 12 du cas §1 : 200 000,00 + 50 000,00 − 45 000,00 − 12 500,50 = 192 499,50. */
export const makeCashBox = (overrides: Partial<CashBoxResponse> = {}): CashBoxResponse => ({
  id: BOX_K1_ID,
  clientId: null,
  number: "CAI-001",
  siteId: SITE_UV18_ID,
  siteCode: "CH-ECO-UV18",
  siteName: "École UV18",
  siteNameAr: null,
  holderUserId: CHEF2_ID,
  holderName: CHEF2_NAME,
  status: "Open",
  openedOn: "2026-11-23",
  closedAt: null,
  closedByName: null,
  lowBalanceThreshold: null,
  balance: 192499.5,
  available: 192499.5,
  pendingFundingAmount: 0,
  pendingReturnAmount: 0,
  receivedAmount: 250000,
  returnedAmount: 0,
  spentAmount: 57500.5,
  toControlCount: 1,
  toControlAmount: 12500.5,
  rejectedAmount: 8000,
  lastHolderOperationAt: "2026-11-29T17:20:00Z",
  marks: [],
  version: "52010",
  createdAt: "2026-11-23T07:00:00Z",
  createdByName: "Direction D.",
  ...overrides,
});

/** K2 : 60 000,00 − 3 750,25 = 56 249,75. */
export const makeCashBoxK2 = (overrides: Partial<CashBoxResponse> = {}): CashBoxResponse =>
  makeCashBox({
    id: BOX_K2_ID,
    siteId: SITE_OL40_ID,
    siteCode: "CH-LOG-OL40",
    siteName: "40 logements",
    balance: 56249.75,
    available: 56249.75,
    receivedAmount: 60000,
    spentAmount: 3750.25,
    toControlCount: 1,
    toControlAmount: 3750.25,
    rejectedAmount: 0,
    version: "52011",
    ...overrides,
  });

export const makeCashTransfer = (overrides: Partial<CashTransferResponse> = {}): CashTransferResponse => ({
  id: FUNDING_ALM002_ID,
  clientId: null,
  clientCreatedAt: null,
  cashBoxId: BOX_K1_ID,
  siteId: SITE_UV18_ID,
  siteCode: "CH-ECO-UV18",
  kind: "Funding",
  number: "ALM-002",
  amount: 50000,
  date: "2026-11-29",
  paymentMode: "Cash",
  reference: null,
  note: null,
  status: "AwaitingConfirmation",
  observedByDirection: false,
  dispute: null,
  confirmedAt: null,
  confirmedByName: null,
  cancellation: null,
  marks: [],
  version: "52020",
  createdAt: "2026-11-29T09:00:00Z",
  createdByName: "Direction D.",
  ...overrides,
});

export const makeCashExpense = (overrides: Partial<CashExpenseResponse> = {}): CashExpenseResponse => ({
  id: EXPENSE_DEC002_ID,
  clientId: null,
  clientCreatedAt: null,
  cashBoxId: BOX_K1_ID,
  siteId: SITE_UV18_ID,
  siteCode: "CH-ECO-UV18",
  holderUserId: CHEF2_ID,
  holderName: CHEF2_NAME,
  number: "DEC-002",
  amount: 12500.5,
  date: "2026-11-26",
  categoryId: CATEGORY_TRANSPORT_ID,
  categoryNameFr: "Transport et déchargement",
  categoryNameAr: "النقل والتفريغ",
  tierId: null,
  beneficiaryName: "Transporteur Kappa",
  note: null,
  noProofReasonCode: null,
  status: "Submitted",
  review: null,
  holderReply: null,
  cancellation: null,
  movedTo: null,
  movedFrom: null,
  photoCount: 1,
  pendingPhotoCount: 0,
  marks: [],
  version: "52030",
  createdAt: "2026-11-26T10:00:00Z",
  createdByName: CHEF2_NAME,
  updatedAt: null,
  updatedByName: null,
  ...overrides,
});

export const makeCashExpenseDetail = (overrides: Partial<CashExpenseDetailResponse> = {}): CashExpenseDetailResponse => ({
  ...makeCashExpense(),
  photos: [{ id: CASH_PHOTO_ID, contentStatus: "Uploaded", sizeBytes: 1200000, takenAt: "2026-11-26T09:58:00Z", createdAt: "2026-11-26T10:00:00Z", createdByName: CHEF2_NAME }],
  history: [
    {
      id: "00000000-0000-7000-8000-000000000a91",
      type: "Created",
      fromStatus: null,
      toStatus: "Submitted",
      reasonCode: null,
      reasonNote: null,
      changes: null,
      actorName: CHEF2_NAME,
      occurredAt: "2026-11-26T10:00:00Z",
      deviceAt: null,
      source: "Api",
    },
  ],
  ...overrides,
});

export const makeCashBoxDetail = (overrides: Partial<CashBoxDetailResponse> = {}): CashBoxDetailResponse => ({
  cashBox: makeCashBox(),
  pendingTransfers: [],
  expensesToComplete: [],
  recentlyRejected: [],
  closureBlockers: null,
  ...overrides,
});

export const makeCashLedgerLine = (overrides: Partial<CashLedgerLine> = {}): CashLedgerLine => ({
  kind: "Expense",
  id: EXPENSE_DEC002_ID,
  number: "DEC-002",
  date: "2026-11-26",
  categoryId: CATEGORY_TRANSPORT_ID,
  categoryNameFr: "Transport et déchargement",
  categoryNameAr: "النقل والتفريغ",
  beneficiaryName: "Transporteur Kappa",
  amount: 12500.5,
  effect: -12500.5,
  balanceAfter: 142499.5,
  status: "Submitted",
  marks: [],
  createdAt: "2026-11-26T10:00:00Z",
  ...overrides,
});

export const makeCashHolder = (overrides: Partial<CashHolderResponse> = {}): CashHolderResponse => ({
  holderUserId: CHEF2_ID,
  holderName: CHEF2_NAME,
  openBoxCount: 2,
  receivedAmount: 310000,
  returnedAmount: 0,
  spentAmount: 61250.75,
  balance: 248749.25,
  available: 248749.25,
  toControlCount: 2,
  toControlAmount: 16250.75,
  rejectedAmount: 8000,
  marks: [],
  boxes: [makeCashBox(), makeCashBoxK2()],
  ...overrides,
});

/** Catégories amorcées par le serveur (extrait) : « Avance ouvrier » exige une personne, « Divers » une remarque. */
export const makeCashCategories = (): CashCategoryResponse[] => [
  { id: CATEGORY_MATERIALS_ID, nameFr: "Matériaux", nameAr: "مواد", requiresPerson: false, requiresNote: false, systemCode: null, sortOrder: 1, isActive: true, version: "1" },
  { id: CATEGORY_TRANSPORT_ID, nameFr: "Transport et déchargement", nameAr: "النقل والتفريغ", requiresPerson: false, requiresNote: false, systemCode: null, sortOrder: 3, isActive: true, version: "1" },
  { id: CATEGORY_ADVANCE_ID, nameFr: "Avance ouvrier", nameAr: "تسبيق للعامل", requiresPerson: true, requiresNote: false, systemCode: "WorkerAdvance", sortOrder: 8, isActive: true, version: "1" },
  { id: CATEGORY_MISC_ID, nameFr: "Divers", nameAr: "متنوعات", requiresPerson: false, requiresNote: true, systemCode: null, sortOrder: 10, isActive: true, version: "1" },
];

export const makeCashSettings = (overrides: Partial<CashSettingsResponse> = {}): CashSettingsResponse => ({
  openingEnabled: true,
  oldExpenseDays: 7,
  largeAmountThreshold: null,
  maxPhotosPerExpense: 5,
  maxPhotoBytes: 5242880,
  noteMaxLength: 200,
  beneficiaryMaxLength: 100,
  referenceMaxLength: 50,
  reasons: {
    noProof: ["VendorWithoutReceipt", "PrivateTransporter", "ReceiptLost", "PaidInHand", "Other"],
    expenseCancellation: ["EntryError", "Duplicate", "GoodsReturned", "WrongBox", "Other"],
    expenseRejection: ["Unjustified", "NotAllowed", "WrongAmount", "Duplicate", "Other"],
    fundingDispute: ["WrongAmount", "NothingReceived", "WrongBox", "Other"],
  },
  ...overrides,
});
