import { useTranslation } from "react-i18next";

import { useSiteTypesListQuery } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";

import { isBuiltInSiteType, SITE_TYPES } from "../types/siteForm.zod";

export interface SiteTypeOption {
  value: string;
  label: string;
  isActive: boolean;
}

/**
 * Types d'ouvrage tenus par le serveur : liste pour les filtres et les formulaires, et nom affiché d'un code. Sans liste
 * (droit absent, réseau), les types de départ restent connus.
 */
export const useSiteTypes = () => {
  const { t } = useTranslation("sites");
  const { language } = useLanguage();
  const { can } = usePermissions();
  const { data } = useSiteTypesListQuery({ includeInactive: true }, { skip: !can(PERMISSIONS_RESOURCES.SITE_TYPES, "View") });
  const known = data?.items ?? [];

  const nameOf = (code: string): string => {
    const type = known.find((candidate) => candidate.code === code);
    if (type) return pickLocalizedName({ name: type.nameFr, nameAr: type.nameAr }, language);
    return isBuiltInSiteType(code) ? t(`types.${code}`) : code;
  };
  const options: SiteTypeOption[] =
    known.length > 0
      ? known.map((type) => ({ value: type.code, label: nameOf(type.code), isActive: type.isActive }))
      : SITE_TYPES.map((code) => ({ value: code, label: nameOf(code), isActive: true }));

  return { options, nameOf };
};
