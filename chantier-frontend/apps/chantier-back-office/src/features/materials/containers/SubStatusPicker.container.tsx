import { Select } from "@mantine/core";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useRequestStatusesGetQuery, useRequestsSetSubStatusMutation } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import type { RequestDetail } from "../types/requestTypes";

/**
 * Choix du sous-statut de la ligne ouverte (ADR 0020) : ceux du statut courant, actifs. Absent sans le droit, sur une demande
 * archivée ou quand aucun sous-statut n'existe pour ce statut. Le serveur reste juge.
 */
export const SubStatusPickerContainer = ({ request }: { request: RequestDetail }) => {
  const { t } = useTranslation("materials");
  const { language } = useLanguage();
  const { can } = usePermissions();
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const allowed = can("Requests.SetSubStatus") && !request.archivedAt;
  const { data } = useRequestStatusesGetQuery({}, { skip: !allowed });
  const [setSubStatus, { isLoading }] = useRequestsSetSubStatusMutation();

  const choices = (data?.subStatuses ?? []).filter((subStatus) => subStatus.parentStatus === request.status);
  const current = request.subStatus?.id ?? null;
  if (!allowed || (choices.length === 0 && current === null)) return null;

  const options = choices.map((subStatus) => ({
    value: subStatus.id,
    label: pickLocalizedName({ name: subStatus.nameFr, nameAr: subStatus.nameAr ?? null }, language),
  }));
  // Un sous-statut désactivé depuis reste affiché tant que la ligne le porte.
  if (request.subStatus && !options.some((option) => option.value === current)) {
    options.unshift({
      value: request.subStatus.id,
      label: pickLocalizedName({ name: request.subStatus.nameFr, nameAr: request.subStatus.nameAr ?? null }, language),
    });
  }

  const choose = async (subStatusId: string | null) => {
    try {
      await setSubStatus({ siteId: request.siteId, requestId: request.id, setSubStatusBody: { subStatusId } }).unwrap();
      showNotification({ type: "success", message: t("subStatus.saved", { number: request.number }) });
    } catch (error) {
      showNotification({ type: "error", message: getMessage(error) });
    }
  };

  return (
    <Select
      label={t("subStatus.label")}
      placeholder={t("subStatus.none")}
      clearable
      // Le retrait passe par la croix : re-cliquer le sous-statut choisi ne doit pas l'enlever.
      allowDeselect={false}
      disabled={isLoading}
      data={options}
      value={current}
      onChange={(value) => void choose(value)}
    />
  );
};
