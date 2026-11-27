import { AppShell } from "@mantine/core";
import { useDisclosure } from "@mantine/hooks";
import { useTranslation } from "react-i18next";
import { Outlet } from "react-router-dom";

import { RoomTypesProviderContainer } from "../../../../features/sites/containers/RoomTypesProvider.container";
import { AppHeader } from "../header/AppHeader.component";
import { SidebarNavigation } from "../sidebarNavigation/SidebarNavigation.component";

import "./dashboardLayout.style.scss";

/** Mise en page de l'espace connecté : en-tête, menu latéral (repliable sur téléphone) et contenu. */
export const DashboardLayout = () => {
  const { t } = useTranslation("common");
  const [menuOpened, { toggle, close }] = useDisclosure(false);

  return (
    <AppShell
      header={{ height: 64 }}
      navbar={{ width: 260, breakpoint: "sm", collapsed: { mobile: !menuOpened } }}
      padding="md"
    >
      <a className="skip-link" href="#main-content">
        {t("nav.skipToContent")}
      </a>
      <AppShell.Header className="app-header">
        <AppHeader menuOpened={menuOpened} onToggleMenu={toggle} />
      </AppShell.Header>
      <AppShell.Navbar p="md" className="app-navbar">
        <AppShell.Section grow className="sidebar-scroll">
          <SidebarNavigation onNavigate={close} />
        </AppShell.Section>
      </AppShell.Navbar>
      <AppShell.Main id="main-content" tabIndex={-1}>
        <RoomTypesProviderContainer>
          <Outlet />
        </RoomTypesProviderContainer>
      </AppShell.Main>
    </AppShell>
  );
};

export default DashboardLayout;
