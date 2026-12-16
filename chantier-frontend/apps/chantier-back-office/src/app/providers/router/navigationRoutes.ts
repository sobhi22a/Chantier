import { AUTHENTICATION_ROUTES } from "@chantier-frontend/authentication";

/** Chemins du back-office (ADR 0007) : `/sign-in`, `/`, `/sites`, `/materials/*`, `/cash/*`, `/catalog/*`, `/team/*`, `/admin/*`, `/unauthorized`. */
export const BACK_OFFICE_ROUTES = {
  BASE: AUTHENTICATION_ROUTES.BASE,
  SIGN_IN: AUTHENTICATION_ROUTES.SIGN_IN,
  CHANGE_PASSWORD: AUTHENTICATION_ROUTES.CHANGE_PASSWORD,
  UNAUTHORIZED: AUTHENTICATION_ROUTES.UNAUTHORIZED,
  SITES: "/sites",
  SITE_DETAIL: "/sites/:siteId",
  ROOM_TYPES: "/room-types",
  SITE_TYPES: "/site-types",
  MATERIAL_REQUESTS: "/materials/requests",
  MATERIAL_TO_APPROVE: "/materials/to-approve",
  MATERIAL_TO_ORDER: "/materials/to-order",
  MATERIAL_DELIVERIES: "/materials/deliveries",
  MATERIAL_FOLLOW_UP: "/materials/follow-up",
  MATERIAL_PURCHASE_ORDER: "/materials/purchase-orders/:siteId/:purchaseOrderId",
  CASH_BOXES: "/cash/boxes",
  CASH_MINE: "/cash/mine",
  CASH_TO_CONTROL: "/cash/to-control",
  CASH_ADVANCES: "/cash/advances",
  CATALOG_PRODUCTS: "/catalog/products",
  CATALOG_SUPPLIERS: "/catalog/suppliers",
  CATALOG_REQUEST_STATUSES: "/catalog/request-statuses",
  CATALOG_UNITS: "/catalog/units",
  TEAM_TIERS: "/team/workers",
  TEAM_TRADES: "/team/trades",
  TEAM_PAYROLL: "/team/payroll",
  TEAM_ATTENDANCE: "/team/attendance",
  TEAM_WORK: "/team/work",
  TEAM_UNIT_RATES: "/team/unit-prices",
  ADMIN_USERS: "/admin/users",
  ADMIN_ROLES: "/admin/roles",
} as const;

export type BackOfficeRouteKeysTypes = keyof typeof BACK_OFFICE_ROUTES;

export const siteDetailPath = (siteId: string): string => `${BACK_OFFICE_ROUTES.SITES}/${siteId}`;

/** Tâches et travail des ouvriers d'un chantier ; `params` pré-remplit les filtres (lien partageable). */
export const siteWorkPath = (siteId: string, params: Record<string, string> = {}): string => {
  const search = new URLSearchParams(params).toString();
  return `${siteDetailPath(siteId)}/work${search ? `?${search}` : ""}`;
};

/**
 * Fiche d'une demande ou d'une livraison ouverte dans un tiroir au-dessus de sa liste : `/materials/requests/:siteId/:requestId`
 * (lien partageable). `search` conserve les filtres de la liste.
 */
export const requestDetailPath = (base: string, siteId: string, requestId: string, search = ""): string =>
  `${base}/${siteId}/${requestId}${search}`;

/** Page d'un bon de commande (lien partageable). */
export const purchaseOrderPath = (siteId: string, purchaseOrderId: string): string => `/materials/purchase-orders/${siteId}/${purchaseOrderId}`;

/** Nouvelle livraison, éventuellement pour une demande : la liste des livraisons ouvre son formulaire (`?create=1`, lien partageable). */
export const newDeliveryPath = (siteId?: string, requestId?: string): string => {
  const params = new URLSearchParams({ create: "1" });
  if (siteId) params.set("siteId", siteId);
  if (requestId) params.set("requestId", requestId);
  return `${BACK_OFFICE_ROUTES.MATERIAL_DELIVERIES}?${params.toString()}`;
};

/** Fiche d'une caisse (`/cash/boxes/:boxId`) : lien partageable, filtres du journal dans `search`. */
export const cashBoxPath = (boxId: string, search = ""): string => `${BACK_OFFICE_ROUTES.CASH_BOXES}/${boxId}${search}`;

/**
 * Dépense ouverte dans un tiroir au-dessus de sa caisse : `/cash/boxes/:boxId/expenses/:expenseId`, ou `/cash/mine/...` quand
 * le titulaire part de « Mes caisses » (il y reste en fermant le tiroir).
 */
export const cashExpensePath = (base: string, boxId: string, expenseId: string, search = ""): string =>
  `${base}/${boxId}/expenses/${expenseId}${search}`;
