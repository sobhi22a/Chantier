import { AppShell } from "@mantine/core";
import { useDisclosure } from "@mantine/hooks";
import { useTranslation } from "react-i18next";
import { Link, Outlet } from "react-router-dom";

import { UnitsProviderContainer } from "../../../../features/catalog/containers/UnitsProvider.container";
import { RoomTypesProviderContainer } from "../../../../features/sites/containers/RoomTypesProvider.container";
import { BACK_OFFICE_ROUTES } from "../../../providers/router/navigationRoutes";
import { AppHeader } from "../header/AppHeader.component";
import { SidebarNavigation } from "../sidebarNavigation/SidebarNavigation.component";

import "./dashboardLayout.style.scss";

const APP_HEADER_HEIGHT = 64;

/**
 * Mise en page de l'espace connecté : menu latéral sur toute la hauteur (logo en haut, repliable sur téléphone), puis,
 * à sa droite (à sa gauche en arabe), l'en-tête et le contenu.
 */
export const DashboardLayout = () => {
  const { t } = useTranslation("common");
  const [menuOpened, { toggle, close }] = useDisclosure(false);

  return (
    <AppShell
      layout="alt"
      header={{ height: APP_HEADER_HEIGHT }}
      navbar={{ width: 260, breakpoint: "sm", collapsed: { mobile: !menuOpened } }}
      padding="md"
    >
      <a className="skip-link" href="#main-content">
        {t("nav.skipToContent")}
      </a>
      <AppShell.Header className="app-header">
        <AppHeader menuOpened={menuOpened} onToggleMenu={toggle} />
      </AppShell.Header>
      <AppShell.Navbar p={0} className="app-navbar">
        <AppShell.Section className="sidebar-brand-slot" h={APP_HEADER_HEIGHT}>
          <Link to={BACK_OFFICE_ROUTES.BASE} className="sidebar-brand" onClick={close} aria-label={t("app.title")}>
            <span className="sidebar-brand__mark" aria-hidden>
              <img src="/logo-256.png" alt="" />
            </span>
            <span className="sidebar-brand__name">{t("app.title")}</span>
          </Link>
        </AppShell.Section>
        <AppShell.Section grow className="sidebar-scroll">
          <SidebarNavigation onNavigate={close} />
        </AppShell.Section>
      </AppShell.Navbar>
      <AppShell.Main id="main-content" tabIndex={-1}>
        <RoomTypesProviderContainer>
          <UnitsProviderContainer>
            <Outlet />
          </UnitsProviderContainer>
        </RoomTypesProviderContainer>
      </AppShell.Main>
    </AppShell>
  );
};

export default DashboardLayout;
