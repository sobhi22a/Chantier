import { Burger, Group, Text } from "@mantine/core";
import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useAuthMeQuery, useAuthUpdateLanguageMutation } from "@chantier-frontend/api-core";
import { LanguageSwitcher, type Language } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { UserMenu } from "./UserMenu.component";

/** Titre de la page affichée : celui de l'onglet (`<title>`), que chaque page renseigne. Suit les changements de page et de langue. */
const useDocumentTitle = () => {
  const [title, setTitle] = useState(() => document.title);

  useEffect(() => {
    const update = () => setTitle(document.title);
    update();
    const observer = new MutationObserver(update);
    observer.observe(document.head, { subtree: true, childList: true, characterData: true });
    return () => observer.disconnect();
  }, []);

  return title;
};

export interface AppHeaderProps {
  menuOpened: boolean;
  onToggleMenu: () => void;
}

/** En-tête : titre, choix de langue (mémorisé sur le compte : `PUT /auth/me/language`) et menu utilisateur. */
export const AppHeader = ({ menuOpened, onToggleMenu }: AppHeaderProps) => {
  const { t } = useTranslation("common");
  const { data: me } = useAuthMeQuery();
  const [updateLanguage] = useAuthUpdateLanguageMutation();
  const { showNotification } = useNotifications();
  const { getMessage } = useApiErrorMessage();
  const pageTitle = useDocumentTitle();

  // La langue change tout de suite à l'écran ; la mémorisation sur le compte vient ensuite. Un échec n'annule pas le choix.
  const rememberLanguage = async (language: Language) => {
    if (me?.language === language) return;
    try {
      await updateLanguage({ updateLanguageRequest: { language } }).unwrap();
    } catch (error) {
      showNotification({ type: "warning", message: getMessage(error) });
    }
  };

  return (
    <Group h="100%" px="md" justify="space-between" wrap="nowrap">
      <Group gap="sm" wrap="nowrap" miw={0}>
        <Burger color="#111111" opened={menuOpened} onClick={onToggleMenu} hiddenFrom="sm" size="sm" aria-label={t("nav.menu")} />
        {pageTitle ? (
          <Text component="h2" className="app-header__page" fw={700} size="lg" m={0} truncate>
            {pageTitle}
          </Text>
        ) : null}
      </Group>
      <Group gap="sm" wrap="nowrap">
        <LanguageSwitcher onLanguageChange={(language) => void rememberLanguage(language)} />
        <UserMenu />
      </Group>
    </Group>
  );
};
