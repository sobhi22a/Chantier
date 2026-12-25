import { chantierApi } from "../generated/chantierApi";
import { BACK_OFFICE_ENTITY_TAGS as TAGS } from "./entitiesTags.config";
import { queryCacheTagsProvider } from "./queryCacheTagsProvider";

/**
 * RTK Query invalide aussi après une mutation en ÉCHEC : sans ce garde-fou, un refus (mauvais mot de passe, 422…)
 * relancerait la lecture du profil ou des listes pour rien (et ferait clignoter l'écran).
 */
const onSuccess =
  <Arg>(tags: (arg: Arg) => readonly { type: (typeof TAGS)[keyof typeof TAGS]; id: string }[]) =>
  (_result: unknown, error: unknown, arg: Arg) =>
    error ? [] : [...tags(arg)];

const LIST = { id: "LIST" } as const;

/** Compteurs et totaux du suivi d'un chantier : ils changent avec tout statut de demande ou de livraison. */
const followUpTag = (siteId: string) => ({ type: TAGS.FOLLOW_UP, id: siteId });

/** Une action sur une demande relit sa fiche, toutes les listes (le statut change, donc la vue aussi) et le suivi du chantier. */
const requestTags = (arg: { siteId: string; requestId: string }) => [
  { type: TAGS.REQUESTS, id: arg.requestId },
  { type: TAGS.REQUESTS, ...LIST },
  followUpTag(arg.siteId),
];

/** Un lot relit chaque fiche concernée et les listes (même si une partie du lot est refusée : le résultat dit laquelle). */
const batchTags = (arg: { siteId: string; requestIdsBody: { requestIds: string[] } }) => [
  ...arg.requestIdsBody.requestIds.map((id) => ({ type: TAGS.REQUESTS, id })),
  { type: TAGS.REQUESTS, ...LIST },
  followUpTag(arg.siteId),
];

/**
 * Une commande change le statut, le reçu et les montants de la demande, et le montant de ses livraisons (nouveau prix) :
 * on relit la demande, les listes de demandes et de livraisons, et le suivi.
 */
const orderTags = (arg: { siteId: string; requestId: string }) => [...requestTags(arg), { type: TAGS.DELIVERIES, ...LIST }];

/**
 * Une livraison recalcule le statut de sa demande (dans les deux sens) : on relit la livraison, les livraisons, la demande
 * qu'elle touche (`requestId` de la réponse) et le suivi. Une livraison sans demande ne touche que les listes de demandes.
 */
const deliveryTags =
  <Arg extends { siteId: string }>(deliveryIdOf: (arg: Arg) => string | null) =>
  (result: { requestId?: string | null } | undefined, error: unknown, arg: Arg) => {
    if (error) return [];
    const deliveryId = deliveryIdOf(arg);
    return [
      ...(deliveryId ? [{ type: TAGS.DELIVERIES, id: deliveryId }] : []),
      { type: TAGS.DELIVERIES, ...LIST },
      { type: TAGS.REQUESTS, ...LIST },
      ...(result?.requestId ? [{ type: TAGS.REQUESTS, id: result.requestId }] : []),
      followUpTag(arg.siteId),
    ];
  };
/** Un bon de commande touche chacune de ses demandes, comme autant de commandes. */
const purchaseOrderTags = (arg: { siteId: string; createPurchaseOrderRequest: { lines: { requestId: string }[] } }) => [
  ...arg.createPurchaseOrderRequest.lines.map((line) => ({ type: TAGS.REQUESTS, id: line.requestId })),
  { type: TAGS.REQUESTS, ...LIST },
  { type: TAGS.DELIVERIES, ...LIST },
  followUpTag(arg.siteId),
];

const ME = [{ type: TAGS.ME, id: "CURRENT" }] as const;

/**
 * Une écriture de caisse recalcule les totaux de la caisse (stockés par le serveur) : on relit la fiche, son journal et les
 * listes de caisses (par chef, mes caisses). Rien n'est recalculé ici.
 */
const cashBoxTags = (boxId: string) => [
  { type: TAGS.CASH_BOXES, id: boxId },
  { type: TAGS.CASH_BOXES, id: `LEDGER-${boxId}` },
  { type: TAGS.CASH_BOXES, ...LIST },
  // Les dépenses à contrôler et les avances de la direction changent avec toute écriture de caisse.
  { type: TAGS.CASH_EXPENSES, ...LIST },
];

/** Une dépense corrigée, annulée ou dont une photo change : sa fiche, et tout ce que la caisse en affiche. */
const cashExpenseTags = (arg: { boxId: string; expenseId: string }) => [{ type: TAGS.CASH_EXPENSES, id: arg.expenseId }, ...cashBoxTags(arg.boxId)];

/**
 * Étiquettes de cache ajoutées aux endpoints générés (le fichier généré n'est jamais modifié).
 * Une mutation invalide les étiquettes de ce qu'elle change : les listes et fiches se relisent seules.
 */
export const enhancedApi = chantierApi.enhanceEndpoints({
  endpoints: {
    // Session
    authMe: { providesTags: [...ME] },
    authLogin: { invalidatesTags: onSuccess(() => ME) },
    authLogout: { invalidatesTags: onSuccess(() => ME) },
    authChangePassword: { invalidatesTags: onSuccess(() => ME) },
    authUpdateLanguage: { invalidatesTags: onSuccess(() => ME) },

    // Référentiel géographique
    referenceWilayas: { providesTags: [{ type: TAGS.REFERENCE, ...LIST }] },
    referenceCommunes: { providesTags: (_result, _error, arg) => [{ type: TAGS.REFERENCE, id: arg.code }] },

    // Chantiers
    sitesList: { providesTags: (result) => queryCacheTagsProvider(TAGS.SITES, result?.items) },
    sitesGet: { providesTags: (result) => (result ? queryCacheTagsProvider(TAGS.SITES, result) : []) },
    sitesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.SITES, ...LIST }]) },
    sitesUpdate: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.SITES, id: arg.siteId }, { type: TAGS.SITES, ...LIST }]) },
    sitesArchive: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.SITES, id: arg.siteId }, { type: TAGS.SITES, ...LIST }]) },
    sitesRestore: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.SITES, id: arg.siteId }, { type: TAGS.SITES, ...LIST }]) },

    // Zones : la liste d'un chantier se relit après toute modification de ses zones.
    zonesList: { providesTags: (result, _error, arg) => [...queryCacheTagsProvider(TAGS.ZONES, result?.items), { type: TAGS.ZONES, id: `SITE-${arg.siteId}` }] },
    zonesGet: { providesTags: (result) => (result ? queryCacheTagsProvider(TAGS.ZONES, result) : []) },
    zonesCreate: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.ZONES, id: `SITE-${arg.siteId}` }]) },
    zonesUpdate: { invalidatesTags: onSuccess((arg: { siteId: string; zoneId: string }) => [{ type: TAGS.ZONES, id: arg.zoneId }, { type: TAGS.ZONES, id: `SITE-${arg.siteId}` }, { type: TAGS.WORK_TASKS, id: arg.siteId }]) },
    zonesCreateStructure: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.ZONES, id: `SITE-${arg.siteId}` }]) },
    zonesDuplicate: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.ZONES, id: `SITE-${arg.siteId}` }]) },
    zonesDelete: { invalidatesTags: onSuccess((arg: { siteId: string; zoneId: string }) => [{ type: TAGS.ZONES, id: arg.zoneId }, { type: TAGS.ZONES, id: `SITE-${arg.siteId}` }]) },
    zonesArchive: { invalidatesTags: onSuccess((arg: { siteId: string; zoneId: string }) => [{ type: TAGS.ZONES, id: arg.zoneId }, { type: TAGS.ZONES, id: `SITE-${arg.siteId}` }, { type: TAGS.WORK_TASKS, id: arg.siteId }]) },
    zonesRestore: { invalidatesTags: onSuccess((arg: { siteId: string; zoneId: string }) => [{ type: TAGS.ZONES, id: arg.zoneId }, { type: TAGS.ZONES, id: `SITE-${arg.siteId}` }, { type: TAGS.WORK_TASKS, id: arg.siteId }]) },

    // Comptes affectés à un chantier.
    siteMembersList: { providesTags: (_result, _error, arg) => [{ type: TAGS.MEMBERS, id: arg.siteId }] },
    siteMembersAssign: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.MEMBERS, id: arg.siteId }]) },
    siteMembersRemove: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.MEMBERS, id: arg.siteId }]) },

    // Catalogue des matériaux (global, tenu par les Achats et l'Admin) : désactiver ne supprime jamais.
    productsList: { providesTags: (result) => queryCacheTagsProvider(TAGS.PRODUCTS, result?.items) },
    productsGet: { providesTags: (result) => (result ? queryCacheTagsProvider(TAGS.PRODUCTS, result) : []) },
    productsCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.PRODUCTS, ...LIST }]) },
    productsUpdate: { invalidatesTags: onSuccess((arg: { productId: string }) => [{ type: TAGS.PRODUCTS, id: arg.productId }, { type: TAGS.PRODUCTS, ...LIST }]) },
    productsActivate: { invalidatesTags: onSuccess((arg: { productId: string }) => [{ type: TAGS.PRODUCTS, id: arg.productId }, { type: TAGS.PRODUCTS, ...LIST }]) },
    productsDeactivate: { invalidatesTags: onSuccess((arg: { productId: string }) => [{ type: TAGS.PRODUCTS, id: arg.productId }, { type: TAGS.PRODUCTS, ...LIST }]) },

    suppliersList: { providesTags: (result) => queryCacheTagsProvider(TAGS.SUPPLIERS, result?.items) },
    suppliersGet: { providesTags: (result) => (result ? queryCacheTagsProvider(TAGS.SUPPLIERS, result) : []) },
    suppliersCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.SUPPLIERS, ...LIST }]) },
    suppliersUpdate: { invalidatesTags: onSuccess((arg: { supplierId: string }) => [{ type: TAGS.SUPPLIERS, id: arg.supplierId }, { type: TAGS.SUPPLIERS, ...LIST }]) },
    suppliersActivate: { invalidatesTags: onSuccess((arg: { supplierId: string }) => [{ type: TAGS.SUPPLIERS, id: arg.supplierId }, { type: TAGS.SUPPLIERS, ...LIST }]) },
    suppliersDeactivate: { invalidatesTags: onSuccess((arg: { supplierId: string }) => [{ type: TAGS.SUPPLIERS, id: arg.supplierId }, { type: TAGS.SUPPLIERS, ...LIST }]) },

    materialSettingsGet: { providesTags: [{ type: TAGS.MATERIAL_SETTINGS, ...LIST }] },

    // Demandes : le serveur calcule statut, reçu, reste et écart ; toute action relit la liste et la fiche touchées.
    requestsList: { providesTags: (result) => queryCacheTagsProvider(TAGS.REQUESTS, result?.items) },
    crossSiteRequestsList: { providesTags: (result) => queryCacheTagsProvider(TAGS.REQUESTS, result?.items) },
    requestsGet: { providesTags: (_result, _error, arg) => [{ type: TAGS.REQUESTS, id: arg.requestId }] },
    requestsSetSubStatus: { invalidatesTags: onSuccess(requestTags) },
    requestStatusesGet: { providesTags: [{ type: TAGS.REQUEST_STATUSES, id: "ALL" }] },
    requestStatusesSaveSetting: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_STATUSES, id: "ALL" }]) },
    requestStatusesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_STATUSES, id: "ALL" }]) },
    // Le nom et la couleur sont recopiés dans les demandes : leurs listes se relisent.
    requestStatusesUpdate: {
      invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_STATUSES, id: "ALL" }, { type: TAGS.REQUESTS, ...LIST }]),
    },
    requestStatusesActivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_STATUSES, id: "ALL" }]) },
    requestStatusesDeactivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_STATUSES, id: "ALL" }]) },
    requestStatusesDelete: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_STATUSES, id: "ALL" }]) },
    requestsCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUESTS, ...LIST }]) },
    requestGroupsCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUESTS, ...LIST }]) },
    requestsUpdate: { invalidatesTags: onSuccess(requestTags) },
    requestsApprove: { invalidatesTags: onSuccess(requestTags) },
    requestsReject: { invalidatesTags: onSuccess(requestTags) },
    requestsCancel: { invalidatesTags: onSuccess(requestTags) },
    requestsReceive: { invalidatesTags: onSuccess(requestTags) },
    requestsSettle: { invalidatesTags: onSuccess(requestTags) },
    requestsLinkProduct: { invalidatesTags: onSuccess(requestTags) },
    requestsArchive: { invalidatesTags: onSuccess(requestTags) },
    requestsRestore: { invalidatesTags: onSuccess(requestTags) },
    requestsApproveBatch: { invalidatesTags: onSuccess(batchTags) },
    requestsArchiveBatch: { invalidatesTags: onSuccess(batchTags) },

    // Commandes (une par demande) : le serveur recalcule statut, reçu, montant ; rien n'est calculé ici.
    ordersCreate: { invalidatesTags: onSuccess(orderTags) },
    ordersUpdate: { invalidatesTags: onSuccess(orderTags) },
    ordersCancel: { invalidatesTags: onSuccess(orderTags) },
    // Bon refusé en entier : les listes se relisent quand même, l'état réel a changé (« déjà commandée »).
    purchaseOrdersCreate: { invalidatesTags: (_result, _error, arg) => purchaseOrderTags(arg) },
    purchaseOrdersGet: { providesTags: (result) => queryCacheTagsProvider(TAGS.REQUESTS, result?.lines) },
    orderSuggestionsLastSuppliers: { providesTags: [{ type: TAGS.REQUESTS, ...LIST }] },
    // Aperçu d'une commande : relu quand une demande ou une fiche produit change (prix saisi, produit rattaché).
    orderSuggestionsPrices: { providesTags: [{ type: TAGS.REQUESTS, ...LIST }, { type: TAGS.PRODUCTS, ...LIST }] },

    // Modèles de demande (ADR 0021).
    requestTemplatesList: { providesTags: [{ type: TAGS.REQUEST_TEMPLATES, id: "ALL" }] },
    requestTemplatesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_TEMPLATES, id: "ALL" }]) },
    requestTemplatesDelete: { invalidatesTags: onSuccess(() => [{ type: TAGS.REQUEST_TEMPLATES, id: "ALL" }]) },

    // Livraisons : une saisie, une correction, une annulation ou un rattachement recalculent la demande liée.
    deliveriesList: { providesTags: (result) => queryCacheTagsProvider(TAGS.DELIVERIES, result?.items) },
    deliveriesGet: { providesTags: (_result, _error, arg) => [{ type: TAGS.DELIVERIES, id: arg.deliveryId }, { type: TAGS.DELIVERIES, ...LIST }] },
    deliveriesCreate: { invalidatesTags: deliveryTags<{ siteId: string }>(() => null) },
    deliveriesUpdate: { invalidatesTags: deliveryTags<{ siteId: string; deliveryId: string }>((arg) => arg.deliveryId) },
    deliveriesCancel: { invalidatesTags: deliveryTags<{ siteId: string; deliveryId: string }>((arg) => arg.deliveryId) },
    deliveriesAttach: {
      invalidatesTags: (result, error, arg) =>
        error
          ? []
          : [
              { type: TAGS.DELIVERIES, id: arg.deliveryId },
              { type: TAGS.DELIVERIES, ...LIST },
              { type: TAGS.REQUESTS, id: arg.attachBody.requestId },
              { type: TAGS.REQUESTS, ...LIST },
              followUpTag(arg.siteId),
              ...(result?.requestId ? [{ type: TAGS.REQUESTS, id: result.requestId }] : []),
            ],
    },
    // Une photo change `photoCount`, `photos` et le badge « BL manquant » de sa livraison.
    photosCreate: { invalidatesTags: onSuccess((arg: { deliveryId: string }) => [{ type: TAGS.DELIVERIES, id: arg.deliveryId }, { type: TAGS.DELIVERIES, ...LIST }]) },
    photosUpload: {
      invalidatesTags: (result, error) =>
        error || !result ? [] : [{ type: TAGS.DELIVERIES, id: result.deliveryId }, { type: TAGS.DELIVERIES, ...LIST }],
    },

    // Comptes et rôles (Admin).
    usersList: { providesTags: (result) => queryCacheTagsProvider(TAGS.USERS, result?.items) },
    usersCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.USERS, ...LIST }, { type: TAGS.ROLES, ...LIST }]) },
    usersUpdate: { invalidatesTags: onSuccess((arg: { userId: string }) => [{ type: TAGS.USERS, id: arg.userId }, { type: TAGS.USERS, ...LIST }, { type: TAGS.ROLES, ...LIST }]) },
    usersActivate: { invalidatesTags: onSuccess((arg: { userId: string }) => [{ type: TAGS.USERS, id: arg.userId }, { type: TAGS.USERS, ...LIST }, { type: TAGS.ROLES, ...LIST }]) },
    usersDeactivate: { invalidatesTags: onSuccess((arg: { userId: string }) => [{ type: TAGS.USERS, id: arg.userId }, { type: TAGS.USERS, ...LIST }, { type: TAGS.ROLES, ...LIST }]) },
    usersResetPassword: { invalidatesTags: onSuccess((arg: { userId: string }) => [{ type: TAGS.USERS, id: arg.userId }, { type: TAGS.USERS, ...LIST }]) },
    rolesList: { providesTags: (result) => queryCacheTagsProvider(TAGS.ROLES, result?.items) },
    rolesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.ROLES, ...LIST }]) },
    rolesUpdate: { invalidatesTags: onSuccess((arg: { roleId: string }) => [{ type: TAGS.ROLES, id: arg.roleId }, { type: TAGS.ROLES, ...LIST }]) },
    rolesPermissions: { providesTags: [{ type: TAGS.ROLES, id: "CATALOG" }] },

    // Métiers, ouvriers et leur affectation aux chantiers.
    tradesList: { providesTags: (result) => queryCacheTagsProvider(TAGS.TRADES, result?.items) },
    tradesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.TRADES, ...LIST }]) },
    tradesUpdate: { invalidatesTags: onSuccess((arg: { tradeId: string }) => [{ type: TAGS.TRADES, id: arg.tradeId }, { type: TAGS.TRADES, ...LIST }, { type: TAGS.TIERS, ...LIST }, { type: TAGS.SITE_TIERS, id: "ALL" }]) },
    tradesActivate: { invalidatesTags: onSuccess((arg: { tradeId: string }) => [{ type: TAGS.TRADES, id: arg.tradeId }, { type: TAGS.TRADES, ...LIST }, { type: TAGS.TIERS, ...LIST }, { type: TAGS.SITE_TIERS, id: "ALL" }]) },
    tradesDeactivate: { invalidatesTags: onSuccess((arg: { tradeId: string }) => [{ type: TAGS.TRADES, id: arg.tradeId }, { type: TAGS.TRADES, ...LIST }, { type: TAGS.TIERS, ...LIST }, { type: TAGS.SITE_TIERS, id: "ALL" }]) },
    roomTypesList: { providesTags: [{ type: TAGS.ROOM_TYPES, id: "ALL" }] },
    roomTypesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.ROOM_TYPES, id: "ALL" }]) },
    roomTypesUpdate: { invalidatesTags: onSuccess(() => [{ type: TAGS.ROOM_TYPES, id: "ALL" }]) },
    roomTypesActivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.ROOM_TYPES, id: "ALL" }]) },
    roomTypesDeactivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.ROOM_TYPES, id: "ALL" }]) },
    roomTypesDelete: { invalidatesTags: onSuccess(() => [{ type: TAGS.ROOM_TYPES, id: "ALL" }]) },
    unitsList: { providesTags: [{ type: TAGS.UNITS, id: "ALL" }] },
    unitsUpdate: { invalidatesTags: onSuccess(() => [{ type: TAGS.UNITS, id: "ALL" }]) },
    unitsActivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.UNITS, id: "ALL" }]) },
    unitsDeactivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.UNITS, id: "ALL" }]) },
    siteTypesList: { providesTags: [{ type: TAGS.SITE_TYPES, id: "ALL" }] },
    siteTypesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.SITE_TYPES, id: "ALL" }]) },
    siteTypesUpdate: { invalidatesTags: onSuccess(() => [{ type: TAGS.SITE_TYPES, id: "ALL" }]) },
    siteTypesActivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.SITE_TYPES, id: "ALL" }]) },
    siteTypesDeactivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.SITE_TYPES, id: "ALL" }]) },
    siteTypesDelete: { invalidatesTags: onSuccess(() => [{ type: TAGS.SITE_TYPES, id: "ALL" }]) },
    tiersList: { providesTags: (result) => queryCacheTagsProvider(TAGS.TIERS, result?.items) },
    tiersCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.TIERS, ...LIST }]) },
    tiersUpdate: { invalidatesTags: onSuccess((arg: { tierId: string }) => [{ type: TAGS.TIERS, id: arg.tierId }, { type: TAGS.TIERS, ...LIST }, { type: TAGS.SITE_TIERS, id: "ALL" }]) },
    tiersActivate: { invalidatesTags: onSuccess((arg: { tierId: string }) => [{ type: TAGS.TIERS, id: arg.tierId }, { type: TAGS.TIERS, ...LIST }, { type: TAGS.SITE_TIERS, id: "ALL" }]) },
    tiersDeactivate: { invalidatesTags: onSuccess((arg: { tierId: string }) => [{ type: TAGS.TIERS, id: arg.tierId }, { type: TAGS.TIERS, ...LIST }, { type: TAGS.SITE_TIERS, id: "ALL" }]) },
    siteTiersList: { providesTags: (_result, _error, arg) => [{ type: TAGS.SITE_TIERS, id: arg.siteId }, { type: TAGS.SITE_TIERS, id: "ALL" }] },
    siteTiersAssign: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.SITE_TIERS, id: arg.siteId }]) },
    siteTiersRemove: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.SITE_TIERS, id: arg.siteId }]) },

    // Tâches d’un chantier : la liste, les ouvriers par zone et le récapitulatif se relisent après toute action.
    workTasksList: { providesTags: (_result, _error, arg) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.WORK_TASKS, id: "ALL" }] },
    workTasksZoneWorkers: { providesTags: (_result, _error, arg) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.WORK_TASKS, id: "ALL" }] },
    workTasksReport: { providesTags: (_result, _error, arg) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.WORK_TASKS, id: "ALL" }] },
    // Confier un travail peut affecter la personne au chantier (la liste des ouvriers se relit) ; la paie suit les tâches.
    workTasksCreate: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.SITE_TIERS, id: arg.siteId }, { type: TAGS.PAYROLL, id: "ALL" }]) },
    workTasksUpdate: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.SITE_TIERS, id: arg.siteId }, { type: TAGS.PAYROLL, id: "ALL" }]) },
    workTasksStart: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.PAYROLL, id: "ALL" }]) },
    workTasksProgress: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.PAYROLL, id: "ALL" }]) },
    workTasksComplete: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.PAYROLL, id: "ALL" }]) },
    workTasksAccept: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.PAYROLL, id: "ALL" }]) },
    workTasksCancel: { invalidatesTags: onSuccess((arg: { siteId: string }) => [{ type: TAGS.WORK_TASKS, id: arg.siteId }, { type: TAGS.PAYROLL, id: "ALL" }]) },

    // Paie : toute écriture relit le mois ; une fiche verrouille ses tâches.
    payrollMonth: { providesTags: [{ type: TAGS.PAYROLL, id: "ALL" }] },
    // Le pointage alimente la paie : même étiquette.
    attendanceMonth: { providesTags: [{ type: TAGS.PAYROLL, id: "ALL" }] },
    attendanceSet: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }]) },
    attendanceDelete: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }]) },
    // Prix par défaut des unités : la paie les reprend, tout changement la fait relire.
    unitRatesList: { providesTags: [{ type: TAGS.PAYROLL, id: "ALL" }] },
    unitRatesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }]) },
    unitRatesUpdate: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }]) },
    unitRatesDelete: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }]) },
    payrollGetSettings: { providesTags: [{ type: TAGS.PAYROLL, id: "ALL" }] },
    payrollTasks: { providesTags: [{ type: TAGS.PAYROLL, id: "ALL" }] },
    payrollHistory: { providesTags: [{ type: TAGS.PAYROLL, id: "ALL" }] },
    payrollGet: { providesTags: [{ type: TAGS.PAYROLL, id: "ALL" }] },
    payrollSetSettings: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }, { type: TAGS.WORK_TASKS, id: "ALL" }]) },
    payrollCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }, { type: TAGS.WORK_TASKS, id: "ALL" }]) },
    payrollUpdate: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }, { type: TAGS.WORK_TASKS, id: "ALL" }]) },
    payrollPay: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }, { type: TAGS.WORK_TASKS, id: "ALL" }]) },
    payrollDelete: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }, { type: TAGS.WORK_TASKS, id: "ALL" }]) },
    payrollGenerate: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }, { type: TAGS.WORK_TASKS, id: "ALL" }]) },
    payrollBonus: { invalidatesTags: onSuccess(() => [{ type: TAGS.PAYROLL, id: "ALL" }, { type: TAGS.WORK_TASKS, id: "ALL" }]) },

    // Caisses (ADR 0023) : le serveur calcule soldes, totaux, marques et solde après chaque ligne ; toute écriture relit la caisse.
    cashBoxesMine: { providesTags: (result) => queryCacheTagsProvider(TAGS.CASH_BOXES, result?.items) },
    cashBoxesGet: { providesTags: (_result, _error, arg) => [{ type: TAGS.CASH_BOXES, id: arg.boxId }] },
    cashBoxesLedger: { providesTags: (_result, _error, arg) => [{ type: TAGS.CASH_BOXES, id: `LEDGER-${arg.boxId}` }] },
    cashHoldersList: {
      providesTags: (result) => [
        { type: TAGS.CASH_BOXES, ...LIST },
        ...(result?.items ?? []).flatMap((holder) => holder.boxes.map((box) => ({ type: TAGS.CASH_BOXES, id: box.id }))),
      ],
    },
    cashBoxesFilters: { providesTags: [{ type: TAGS.CASH_BOXES, ...LIST }] },
    cashBoxesEligibleHolders: { providesTags: [{ type: TAGS.CASH_BOXES, ...LIST }] },
    cashBoxesOpen: { invalidatesTags: onSuccess(() => [{ type: TAGS.CASH_BOXES, ...LIST }]) },
    // Catégories de dépense : une liste (actives, ou toutes pour l'écran de gestion), rechargée après chaque ajout, modification ou désactivation.
    cashCategoriesList: { providesTags: [{ type: TAGS.CASH_CATEGORIES, id: "ALL" }] },
    cashCategoriesCreate: { invalidatesTags: onSuccess(() => [{ type: TAGS.CASH_CATEGORIES, id: "ALL" }]) },
    cashCategoriesUpdate: { invalidatesTags: onSuccess(() => [{ type: TAGS.CASH_CATEGORIES, id: "ALL" }]) },
    cashCategoriesActivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.CASH_CATEGORIES, id: "ALL" }]) },
    cashCategoriesDeactivate: { invalidatesTags: onSuccess(() => [{ type: TAGS.CASH_CATEGORIES, id: "ALL" }]) },
    cashBoxesSetThreshold: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashFundingsCreate: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashFundingsCancel: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashFundingsConfirm: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashFundingsDispute: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashExpensesGet: { providesTags: (_result, _error, arg) => [{ type: TAGS.CASH_EXPENSES, id: arg.expenseId }] },
    cashExpensesCreate: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashExpensesUpdate: { invalidatesTags: onSuccess(cashExpenseTags) },
    cashExpensesCancel: { invalidatesTags: onSuccess(cashExpenseTags) },
    // Une photo annoncée ou retirée change `pendingPhotoCount` et les marques de la dépense ; la réception du fichier aussi.
    cashExpensesResubmit: { invalidatesTags: onSuccess(cashExpenseTags) },
    // Mettre sur une autre caisse : l'ancienne et la nouvelle caisse changent de solde.
    cashExpensesMove: {
      invalidatesTags: onSuccess((arg: { boxId: string; expenseId: string; moveCashExpenseRequest: { targetCashBoxId: string } }) => [
        ...cashExpenseTags(arg),
        ...cashBoxTags(arg.moveCashExpenseRequest.targetCashBoxId),
      ]),
    },
    // Contrôle de la direction : la dépense, la caisse (rejetée : le montant revient au solde) et la liste « à contrôler ».
    cashControlList: { providesTags: [{ type: TAGS.CASH_EXPENSES, ...LIST }] },
    cashControlApprove: { invalidatesTags: onSuccess(cashExpenseTags) },
    cashControlReject: { invalidatesTags: onSuccess(cashExpenseTags) },
    cashControlRequestInfo: { invalidatesTags: onSuccess(cashExpenseTags) },
    cashControlUndoReview: { invalidatesTags: onSuccess(cashExpenseTags) },
    // Un lot touche plusieurs caisses, inconnues ici : tout ce qui vient des caisses se relit.
    cashControlApproveBatch: { invalidatesTags: (_result, error) => (error ? [] : [TAGS.CASH_BOXES, TAGS.CASH_EXPENSES]) },
    cashReturnsCreate: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashReturnsCreateObserved: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashReturnsConfirm: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashReturnsDispute: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashReturnsCancel: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashBoxesClose: { invalidatesTags: onSuccess((arg: { boxId: string }) => cashBoxTags(arg.boxId)) },
    cashAdvancesForCash: { providesTags: [{ type: TAGS.CASH_EXPENSES, ...LIST }] },
    cashAdvancesForPayroll: { providesTags: [{ type: TAGS.CASH_EXPENSES, ...LIST }] },
    cashPhotosCreate: { invalidatesTags: onSuccess(cashExpenseTags) },
    cashPhotosDelete: { invalidatesTags: onSuccess(cashExpenseTags) },
    cashPhotosUpload: {
      invalidatesTags: (result, error) =>
        error || !result ? [] : cashExpenseTags({ boxId: result.cashBoxId, expenseId: result.expenseId }),
    },

    followUpGet: { providesTags: (_result, _error, arg) => [followUpTag(arg.siteId)] },
  },
});
