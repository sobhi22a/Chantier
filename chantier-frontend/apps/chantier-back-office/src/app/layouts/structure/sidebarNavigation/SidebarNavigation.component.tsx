import { NavLink, Stack, Text } from "@mantine/core";
import {
  IconBuilding,
  IconBuildingCommunity,
  IconCalendarUser,
  IconCash,
  IconCashBanknote,
  IconChartBar,
  IconClipboardList,
  IconDoor,
  IconHelmet,
  IconListCheck,
  IconReportMoney,
  IconChecklist,
  IconPackage,
  IconRulerMeasure,
  IconRuler2,
  IconShieldLock,
  IconTool,
  IconTruck,
  IconUsers,
  IconWallet,
  IconTags,
} from "@tabler/icons-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { Link, useLocation } from "react-router-dom";

import { CASH_OVERVIEW_PERMISSIONS, FOLLOW_UP_PERMISSIONS, PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";

import { BACK_OFFICE_ROUTES } from "../../../providers/router/navigationRoutes";

const Section = ({ title, children }: { title: string; children: ReactNode }) => (
  <Stack gap="xs">
    <Text component="h2" size="xs" fw={700} tt="uppercase" c="dimmed" m={0}>
      {title}
    </Text>
    {children}
  </Stack>
);

/**
 * Menu latéral : « Chantiers », « Approvisionnement », « Caisse », « Équipes », « Administration » et « Catalogue ». Une entrée interdite n'est pas affichée
 * (le serveur refuse de toute façon) ; une section sans entrée disparaît.
 */
export const SidebarNavigation = ({ onNavigate }: { onNavigate?: () => void }) => {
  const { t } = useTranslation("common");
  const { can } = usePermissions();
  const { pathname } = useLocation();

  const isActive = (route: string) => pathname === route || pathname.startsWith(`${route}/`);
  const item = (route: string, label: string, icon: ReactNode) => (
    <NavLink component={Link} to={route} label={label} leftSection={icon} active={isActive(route)} variant="filled" onClick={onNavigate} />
  );

  const canSeeSites = can(PERMISSIONS_RESOURCES.SITES, "View");
  // La liste ne s'ouvre au menu qu'à qui la tient.
  const canManageRoomTypes = can(PERMISSIONS_RESOURCES.ROOM_TYPES, "Create") || can(PERMISSIONS_RESOURCES.ROOM_TYPES, "Update");
  const canManageSiteTypes = can(PERMISSIONS_RESOURCES.SITE_TYPES, "Create") || can(PERMISSIONS_RESOURCES.SITE_TYPES, "Update");
  const canSeeTasks = can(PERMISSIONS_RESOURCES.TASKS, "View");
  const canSeeRequests = can(PERMISSIONS_RESOURCES.REQUESTS, "View");
  const canSeeDeliveries = can("Deliveries.View");
  const canSeeFollowUp = FOLLOW_UP_PERMISSIONS.some((permission) => can(permission));
  const canSeeCashOverview = CASH_OVERVIEW_PERMISSIONS.some((permission) => can(permission));
  const canUseCash = can("CashBoxes.Use");
  const canControlCash = can("CashExpenses.Control");
  const canSeeProducts = can(PERMISSIONS_RESOURCES.PRODUCTS, "View");
  const canSeeSuppliers = can(PERMISSIONS_RESOURCES.SUPPLIERS, "View");
  const canManageStatuses = can("RequestStatuses.Update");
  const canManageUnits = can(PERMISSIONS_RESOURCES.UNITS, "Update");
  const canSeeTiers = can(PERMISSIONS_RESOURCES.TIERS, "View");
  // La liste des métiers ne s'ouvre au menu qu'à qui la tient ou voit les ouvriers.
  const canSeeTrades = canSeeTiers && can(PERMISSIONS_RESOURCES.TRADES, "View");
  const canSeePayroll = can(PERMISSIONS_RESOURCES.PAYROLL, "View");
  const canSeeAttendance = can(PERMISSIONS_RESOURCES.ATTENDANCE, "View");
  const canSeeUsers = can(PERMISSIONS_RESOURCES.USERS, "View");
  const canSeeRoles = can(PERMISSIONS_RESOURCES.ROLES, "View");

  return (
    <nav aria-label={t("nav.menu")}>
      <Stack gap="lg">
        <Section title={t("nav.sites")}>
          {canSeeSites ? item(BACK_OFFICE_ROUTES.SITES, t("nav.mySites"), <IconBuilding size={20} aria-hidden />) : null}
          {canManageSiteTypes
            ? item(BACK_OFFICE_ROUTES.SITE_TYPES, t("nav.siteTypes"), <IconBuildingCommunity size={20} aria-hidden />)
            : null}
          {canManageRoomTypes ? item(BACK_OFFICE_ROUTES.ROOM_TYPES, t("nav.roomTypes"), <IconDoor size={20} aria-hidden />) : null}
        </Section>
        {canSeeRequests || canSeeDeliveries || canSeeFollowUp ? (
          <Section title={t("nav.supply")}>
            {/* Une seule entrée pour tout le flux : les bons de livraison sont un onglet de la page « Demandes ». */}
            {canSeeRequests || canSeeDeliveries ? (
              <NavLink
                component={Link}
                to={canSeeRequests ? BACK_OFFICE_ROUTES.MATERIAL_REQUESTS : BACK_OFFICE_ROUTES.MATERIAL_DELIVERIES}
                label={t("nav.requests")}
                leftSection={<IconClipboardList size={20} aria-hidden />}
                active={isActive(BACK_OFFICE_ROUTES.MATERIAL_REQUESTS) || isActive(BACK_OFFICE_ROUTES.MATERIAL_DELIVERIES)}
                variant="filled"
                onClick={onNavigate}
              />
            ) : null}
            {canSeeFollowUp
              ? item(BACK_OFFICE_ROUTES.MATERIAL_FOLLOW_UP, t("nav.followUp"), <IconChartBar size={20} aria-hidden />)
              : null}
          </Section>
        ) : null}
        {canSeeCashOverview || canUseCash ? (
          <Section title={t("nav.cash")}>
            {canSeeCashOverview ? item(BACK_OFFICE_ROUTES.CASH_BOXES, t("nav.cashBoxes"), <IconCashBanknote size={20} aria-hidden />) : null}
            {canControlCash ? item(BACK_OFFICE_ROUTES.CASH_TO_CONTROL, t("nav.cashToControl"), <IconChecklist size={20} aria-hidden />) : null}
            {canUseCash ? item(BACK_OFFICE_ROUTES.CASH_MINE, t("nav.cashMine"), <IconCash size={20} aria-hidden />) : null}
            {canSeeCashOverview || canUseCash ? item(BACK_OFFICE_ROUTES.CASH_ADVANCES, t("nav.cashAdvances"), <IconReportMoney size={20} aria-hidden />) : null}
          </Section>
        ) : null}
        {canSeeTiers || canSeePayroll || canSeeTasks || canSeeAttendance ? (
          <Section title={t("nav.team")}>
            {canSeeTiers ? item(BACK_OFFICE_ROUTES.TEAM_TIERS, t("nav.workers"), <IconHelmet size={20} aria-hidden />) : null}
            {canSeeTrades ? item(BACK_OFFICE_ROUTES.TEAM_TRADES, t("nav.trades"), <IconTool size={20} aria-hidden />) : null}
            {canSeeTasks ? item(BACK_OFFICE_ROUTES.TEAM_WORK, t("nav.work"), <IconListCheck size={20} aria-hidden />) : null}
            {canSeeAttendance
              ? item(BACK_OFFICE_ROUTES.TEAM_ATTENDANCE, t("nav.attendance"), <IconCalendarUser size={20} aria-hidden />)
              : null}
            {canSeePayroll ? item(BACK_OFFICE_ROUTES.TEAM_PAYROLL, t("nav.payroll"), <IconWallet size={20} aria-hidden />) : null}
            {canSeePayroll
              ? item(BACK_OFFICE_ROUTES.TEAM_UNIT_RATES, t("nav.unitRates"), <IconRulerMeasure size={20} aria-hidden />)
              : null}
          </Section>
        ) : null}
        {canSeeUsers || canSeeRoles ? (
          <Section title={t("nav.administration")}>
            {canSeeUsers ? item(BACK_OFFICE_ROUTES.ADMIN_USERS, t("nav.users"), <IconUsers size={20} aria-hidden />) : null}
            {canSeeRoles ? item(BACK_OFFICE_ROUTES.ADMIN_ROLES, t("nav.roles"), <IconShieldLock size={20} aria-hidden />) : null}
          </Section>
        ) : null}
        {canSeeProducts || canSeeSuppliers || canManageStatuses || canManageUnits ? (
          <Section title={t("nav.catalog")}>
            {canSeeProducts
              ? item(BACK_OFFICE_ROUTES.CATALOG_PRODUCTS, t("nav.products"), <IconPackage size={20} aria-hidden />)
              : null}
            {canSeeSuppliers
              ? item(BACK_OFFICE_ROUTES.CATALOG_SUPPLIERS, t("nav.suppliers"), <IconTruck size={20} aria-hidden />)
              : null}
            {canManageStatuses
              ? item(BACK_OFFICE_ROUTES.CATALOG_REQUEST_STATUSES, t("nav.requestStatuses"), <IconTags size={20} aria-hidden />)
              : null}
            {canManageUnits ? item(BACK_OFFICE_ROUTES.CATALOG_UNITS, t("nav.units"), <IconRuler2 size={20} aria-hidden />) : null}
          </Section>
        ) : null}
      </Stack>
    </nav>
  );
};
