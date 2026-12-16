export const AUTHENTICATION_ROUTES = {
  BASE: "/",
  SIGN_IN: "/sign-in",
  CHANGE_PASSWORD: "/change-password",
  UNAUTHORIZED: "/unauthorized",
  WILD_CARD: "*",
} as const;

export type AuthRouteKeysTypes = keyof typeof AUTHENTICATION_ROUTES;

/**
 * Ressources du catalogue de permissions du serveur (`Ressource.Action`, ADR 0005).
 * Le serveur reste juge : ces clés servent à masquer ce que l'utilisateur ne peut pas faire.
 */
export const PERMISSIONS_RESOURCES = {
  SITES: "Sites",
  ZONES: "Zones",
  SITE_MEMBERS: "SiteMembers",
  ALL_SITES: "AllSites",
  CONTRACT_AMOUNT: "ContractAmount",
  PRODUCTS: "Products",
  SUPPLIERS: "Suppliers",
  REQUESTS: "Requests",
  REQUEST_STATUSES: "RequestStatuses",
  REQUEST_TEMPLATES: "RequestTemplates",
  USERS: "Users",
  USER_PHONE: "UserPhone",
  ROLES: "Roles",
  TRADES: "Trades",
  ROOM_TYPES: "RoomTypes",
  SITE_TYPES: "SiteTypes",
  UNITS: "Units",
  TIERS: "Tiers",
  TIER_PHONE: "TierPhone",
  SITE_TIERS: "SiteTiers",
  TASKS: "Tasks",
  PAYROLL: "Payroll",
  ATTENDANCE: "Attendance",
} as const;

export type PermissionResourceKey = (typeof PERMISSIONS_RESOURCES)[keyof typeof PERMISSIONS_RESOURCES];
