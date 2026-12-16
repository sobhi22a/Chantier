import { createBrowserRouter, Navigate, Outlet, type RouteObject } from "react-router-dom";

import {
  AuthGuardComponent,
  AuthProviderComponent,
  CASH_OVERVIEW_PERMISSIONS,
  ChangePasswordPageComponent,
  DefaultRedirectComponent,
  FOLLOW_UP_PERMISSIONS,
  PermissionsGuardComponent,
  PERMISSIONS_RESOURCES,
  SignInComponent,
} from "@chantier-frontend/authentication";
import {
  GenericErrorFallbackComponent,
  GenericLoaderComponent,
  GenericUnauthorizedComponent,
} from "@chantier-frontend/user-interface";

import DashboardLayout from "../../layouts/structure/dashboard/DashboardLayout.component";
import { LegacyRequestsRedirect } from "./LegacyRequestsRedirect.component";
import { BACK_OFFICE_ROUTES } from "./navigationRoutes";
import { DEFAULT_ROUTES } from "./routesMapping";

// Pages des matériaux chargées à la demande (une copie de code par route).
const loadRequestsSection = async () => ({
  Component: (await import("../../../features/materials/sections/Requests.section")).default,
});
const loadDeliveriesSection = async () => ({
  Component: (await import("../../../features/materials/sections/Deliveries.section")).default,
});
const loadFollowUpSection = async () => ({
  Component: (await import("../../../features/materials/sections/FollowUp.section")).default,
});

// Pages de la caisse chargées à la demande (une copie de code par route).
const loadBoxesSection = async () => ({
  Component: (await import("../../../features/cash/sections/Boxes.section")).default,
});
const loadMyBoxesSection = async () => ({
  Component: (await import("../../../features/cash/sections/MyBoxes.section")).default,
});
const loadBoxDetailSection = async () => ({
  Component: (await import("../../../features/cash/sections/BoxDetail.section")).default,
});
const loadToControlSection = async () => ({
  Component: (await import("../../../features/cash/sections/ToControl.section")).default,
});
const loadAdvancesSection = async () => ({
  Component: (await import("../../../features/cash/sections/Advances.section")).default,
});

// =============== ROUTES =============== //
// Exportées séparément pour que les tests puissent les monter dans un routeur en mémoire.
// Les pages des chantiers sont chargées à la demande (une copie de code par route).
export const backOfficeRoutes: RouteObject[] = [
  {
    // La session (`GET /auth/me`) est chargée une fois pour toutes les routes.
    element: (
      <AuthProviderComponent>
        <Outlet />
      </AuthProviderComponent>
    ),
    errorElement: <GenericErrorFallbackComponent />,
    HydrateFallback: () => <GenericLoaderComponent height="100dvh" />,
    children: [
      {
        path: BACK_OFFICE_ROUTES.SIGN_IN,
        element: (
          <AuthGuardComponent access="anonymous">
            <SignInComponent />
          </AuthGuardComponent>
        ),
      },
      {
        path: BACK_OFFICE_ROUTES.CHANGE_PASSWORD,
        element: (
          <AuthGuardComponent access="authenticated-any">
            <ChangePasswordPageComponent />
          </AuthGuardComponent>
        ),
      },
      {
        element: (
          <AuthGuardComponent access="authenticated">
            <DashboardLayout />
          </AuthGuardComponent>
        ),
        children: [
          { index: true, element: <DefaultRedirectComponent routes={DEFAULT_ROUTES} /> },
          {
            path: BACK_OFFICE_ROUTES.SITES,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.SITES}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [
              {
                index: true,
                lazy: async () => ({
                  Component: (await import("../../../features/sites/sections/SitesBrowser.section")).default,
                }),
              },
              {
                path: ":siteId",
                lazy: async () => ({
                  Component: (await import("../../../features/sites/sections/SiteDetail.section")).default,
                }),
              },
              {
                path: ":siteId/work",
                element: (
                  <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.TASKS}>
                    <Outlet />
                  </PermissionsGuardComponent>
                ),
                children: [
                  {
                    index: true,
                    lazy: async () => ({
                      Component: (await import("../../../features/works/sections/SiteWork.section")).default,
                    }),
                  },
                ],
              },
            ],
          },
          {
            path: BACK_OFFICE_ROUTES.MATERIAL_REQUESTS,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.REQUESTS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            // La fiche s'ouvre dans un tiroir au-dessus de la même liste : même page, adresse partageable.
            children: [
              { index: true, lazy: loadRequestsSection },
              { path: ":siteId/:requestId", lazy: loadRequestsSection },
            ],
          },
          {
            path: BACK_OFFICE_ROUTES.MATERIAL_PURCHASE_ORDER,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.REQUESTS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [
              { index: true, lazy: async () => ({ Component: (await import("../../../features/materials/sections/PurchaseOrder.section")).default }) },
            ],
          },
          // Anciennes pages devenues des onglets : les droits sont ceux de la page « Demandes ».
          { path: `${BACK_OFFICE_ROUTES.MATERIAL_TO_APPROVE}/*`, element: <LegacyRequestsRedirect view="toApprove" /> },
          { path: `${BACK_OFFICE_ROUTES.MATERIAL_TO_ORDER}/*`, element: <LegacyRequestsRedirect view="toOrder" /> },
          {
            path: BACK_OFFICE_ROUTES.MATERIAL_DELIVERIES,
            element: (
              <PermissionsGuardComponent permission="Deliveries.View">
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [
              { index: true, lazy: loadDeliveriesSection },
              { path: ":siteId/:deliveryId", lazy: loadDeliveriesSection },
            ],
          },
          {
            path: BACK_OFFICE_ROUTES.MATERIAL_FOLLOW_UP,
            element: (
              <PermissionsGuardComponent anyOf={FOLLOW_UP_PERMISSIONS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [
              { index: true, lazy: loadFollowUpSection },
              { path: ":siteId/:requestId", lazy: loadFollowUpSection },
            ],
          },
          {
            // Caisses de tous les chefs (direction, ou contrôle accordé : ses chantiers seulement) : le serveur filtre.
            path: BACK_OFFICE_ROUTES.CASH_BOXES,
            element: (
              <PermissionsGuardComponent anyOf={CASH_OVERVIEW_PERMISSIONS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: loadBoxesSection }],
          },
          {
            // Dépenses de tous les chefs à contrôler : le droit de contrôle est celui de la direction ou d'un rôle délégué.
            path: BACK_OFFICE_ROUTES.CASH_TO_CONTROL,
            element: (
              <PermissionsGuardComponent permission="CashExpenses.Control">
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: loadToControlSection }],
          },
          {
            // Avances aux personnes : la direction (toutes les caisses visibles) et les titulaires (les leurs).
            path: BACK_OFFICE_ROUTES.CASH_ADVANCES,
            element: (
              <PermissionsGuardComponent anyOf={["CashBoxes.ViewAll", "CashBoxes.Use"]}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: loadAdvancesSection }],
          },
          {
            // Mes caisses (titulaire) : la dépense s'ouvre dans un tiroir au-dessus de la même page.
            path: BACK_OFFICE_ROUTES.CASH_MINE,
            element: (
              <PermissionsGuardComponent permission="CashBoxes.Use">
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [
              { index: true, lazy: loadMyBoxesSection },
              { path: ":boxId/expenses/:expenseId", lazy: loadMyBoxesSection },
            ],
          },
          {
            // Fiche d'une caisse et sa dépense ; la visibilité d'une caisse est jugée par le serveur (404 sinon).
            path: `${BACK_OFFICE_ROUTES.CASH_BOXES}/:boxId`,
            element: (
              <PermissionsGuardComponent permission="CashBoxes.View">
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [
              { index: true, lazy: loadBoxDetailSection },
              { path: "expenses/:expenseId", lazy: loadBoxDetailSection },
            ],
          },
          {
            path: BACK_OFFICE_ROUTES.CATALOG_PRODUCTS,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.PRODUCTS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/catalog/sections/Products.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.CATALOG_SUPPLIERS,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.SUPPLIERS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/catalog/sections/Suppliers.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.CATALOG_REQUEST_STATUSES,
            element: (
              <PermissionsGuardComponent permission="RequestStatuses.Update">
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/catalog/sections/RequestStatuses.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.CATALOG_UNITS,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.UNITS} action="Update">
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/catalog/sections/Units.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.TEAM_TIERS,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.TIERS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/tiers/sections/Tiers.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.ROOM_TYPES,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.ROOM_TYPES}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/sites/sections/RoomTypes.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.SITE_TYPES,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.SITE_TYPES}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/sites/sections/SiteTypes.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.TEAM_WORK,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.TASKS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/works/sections/Work.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.TEAM_ATTENDANCE,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.ATTENDANCE}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/attendance/sections/Attendance.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.TEAM_UNIT_RATES,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.PAYROLL}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/payroll/sections/UnitRates.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.TEAM_TRADES,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.TRADES}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/tiers/sections/Trades.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.TEAM_PAYROLL,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.PAYROLL}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/payroll/sections/Payroll.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.ADMIN_USERS,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.USERS}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/admin/sections/Users.section")).default }) }],
          },
          {
            path: BACK_OFFICE_ROUTES.ADMIN_ROLES,
            element: (
              <PermissionsGuardComponent resourceKey={PERMISSIONS_RESOURCES.ROLES}>
                <Outlet />
              </PermissionsGuardComponent>
            ),
            children: [{ index: true, lazy: async () => ({ Component: (await import("../../../features/admin/sections/Roles.section")).default }) }],
          },
          { path: BACK_OFFICE_ROUTES.UNAUTHORIZED, element: <GenericUnauthorizedComponent /> },
        ],
      },
      { path: "*", element: <Navigate to={BACK_OFFICE_ROUTES.BASE} replace /> },
    ],
  },
];

export const backOfficeRouter = createBrowserRouter(backOfficeRoutes);
