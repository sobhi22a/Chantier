import type { MaterialRequestDetailResponse, MaterialRequestResponse, RequestDeliveryItem, RequestHistoryItem, RequestLineSummary } from "@chantier-frontend/api-core";
import type { CanCheck } from "@chantier-frontend/authentication";

export const REQUEST_STATUSES = ["Requested", "Validated", "Rejected", "Ordered", "PartiallyDelivered", "Delivered", "Received", "Cancelled"] as const;
export const REQUEST_PRIORITIES = ["Normal", "Urgent", "Blocking"] as const;
/** Vues du serveur affichées par la page unique « Demandes » (CA-MAT-002.5, 013.1). */
export const REQUEST_VIEWS = ["toFollow", "toApprove", "toOrder", "expected", "toReceive", "late", "received", "closed", "archived"] as const;
export type RequestViewCode = (typeof REQUEST_VIEWS)[number];

/** Vues regroupées sous l'onglet « Terminées ». */
export const DONE_VIEWS = ["received", "closed", "archived"] as const;
export type DoneViewCode = (typeof DONE_VIEWS)[number];
export const isDoneView = (view: RequestViewCode): view is DoneViewCode => DONE_VIEWS.some((done) => done === view);

/** Files où il reste quelque chose à faire : triées par urgence. */
export const WORK_VIEWS: readonly RequestViewCode[] = ["toApprove", "toOrder", "expected", "toReceive", "late"];
/** Files traitées par lot (valider, commander). */
export const BATCH_VIEWS: readonly RequestViewCode[] = ["toApprove", "toOrder"];

/** Onglets de la page unique, dans l'ordre du flux ; `deliveries` est la liste des bons de livraison. */
export const REQUEST_TABS = ["toFollow", "toApprove", "toOrder", "expected", "toReceive", "late", "done", "deliveries"] as const;
export type RequestTab = (typeof REQUEST_TABS)[number];
export const tabOfView = (view: RequestViewCode): RequestTab => (isDoneView(view) ? "done" : view);
export const viewOfTab = (tab: Exclude<RequestTab, "deliveries">): RequestViewCode => (tab === "done" ? "received" : tab);

/** Onglet ouvert sans `view` dans l'adresse : la file de travail de l'utilisateur, déduite de ses permissions. */
export const defaultRequestView = (can: CanCheck): RequestViewCode => {
  if (can("Requests.Approve")) return "toApprove";
  if (can("Orders.Create")) return "toOrder";
  if (can("Requests.Receive")) return "toReceive";
  return "toFollow";
};

/** Les cinq vues du suivi d'un chantier (CA-MAT-013.1) : chacune est une vue du serveur et un compteur de `GET /follow-up`. */
export const FOLLOW_UP_VIEWS = ["toApprove", "toOrder", "expected", "late", "toReceive"] as const;
export type FollowUpView = (typeof FOLLOW_UP_VIEWS)[number];
export const isFollowUpView = (value: string | null): value is FollowUpView => FOLLOW_UP_VIEWS.some((view) => view === value);

/** Vue demandée par l'adresse : une valeur inconnue est ignorée. */
export const isRequestView =(value: string | null): value is RequestViewCode => REQUEST_VIEWS.some((view) => view === value);

/**
 * Détail d'une demande : le générateur d'OpenAPI rend tous les champs du détail facultatifs (héritage de schéma).
 * Le serveur les renvoie toujours : on les relit comme une demande complète plus son historique.
 */
export type RequestDetail = MaterialRequestResponse & {
  history?: RequestHistoryItem[];
  deliveries?: RequestDeliveryItem[] | null;
  lines?: RequestLineSummary[] | null;
};

export const asRequestDetail = (response: MaterialRequestDetailResponse): RequestDetail => response as RequestDetail;

/** Demandes dont l'état est définitif : les seules qu'on archive (CA-MAT-014.1). */
export const ARCHIVABLE_STATUSES: readonly string[] = ["Rejected", "Cancelled", "Received"];
export const OPEN_STATUSES: readonly string[] = ["Requested", "Validated", "Ordered", "PartiallyDelivered", "Delivered"];

/** Regroupe des demandes par chantier : les lots (valider, archiver) sont des routes de chantier. */
export const groupBySite = <T extends { siteId: string }>(requests: readonly T[]): Map<string, T[]> => {
  const grouped = new Map<string, T[]>();
  for (const request of requests) grouped.set(request.siteId, [...(grouped.get(request.siteId) ?? []), request]);
  return grouped;
};
