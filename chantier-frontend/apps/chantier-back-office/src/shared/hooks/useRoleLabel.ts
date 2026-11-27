import { useTranslation } from "react-i18next";

/** Nom d'un rôle : les rôles fixes sont traduits, un rôle créé par l'administrateur garde son nom. */
export const useRoleLabel = () => {
  const { t } = useTranslation("common");
  return (role: string): string => t(`roles.${role as "Admin"}`, { defaultValue: role });
};
