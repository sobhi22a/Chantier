import { useTranslation } from "react-i18next";

import { useRequestStatusesGetQuery, type RequestStatus } from "@chantier-frontend/api-core";
import { useLanguage } from "@chantier-frontend/i18n";

/**
 * Libellé et couleur d'un statut système, tels que l'administrateur les a choisis (ADR 0020) ; sinon ceux de l'application.
 * Le code du statut et les règles ne changent jamais.
 */
export const useRequestStatusDisplay = () => {
  const { t } = useTranslation("materials");
  const { language } = useLanguage();
  const { data } = useRequestStatusesGetQuery({});
  const settingOf = (status: string) => data?.statuses.find((setting) => setting.status === status);

  return {
    label: (status: RequestStatus | string): string => {
      const setting = settingOf(status);
      const chosen = language === "ar" ? setting?.labelAr : setting?.labelFr;
      return chosen ?? t(`status.${status}`, { defaultValue: status });
    },
    color: (status: RequestStatus | string): string | undefined => settingOf(status)?.color ?? undefined,
  };
};
