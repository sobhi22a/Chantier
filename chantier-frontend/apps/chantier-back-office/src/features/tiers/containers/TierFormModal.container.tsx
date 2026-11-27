import { Modal } from "@mantine/core";
import { useRef, useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useReferenceCommunesQuery,
  useReferenceWilayasQuery,
  useTiersCreateMutation,
  useTiersUpdateMutation,
  type TierResponse,
  type TradeResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { TierForm } from "../components/TierForm.component";
import {
  emptyTierFormValues,
  tierToFormValues,
  toCreateTierRequest,
  toUpdateTierRequest,
  type TierFormValues,
} from "../types/tierForm.zod";

export interface TierFormModalContainerProps {
  /** Personne à modifier ; absente pour une création. */
  tier?: TierResponse;
  /** Tous les métiers, désactivés compris (une personne peut en garder un). */
  trades: readonly TradeResponse[];
  onClose: () => void;
}

/** Création (idempotente par `clientId`) et modification d'une personne (avec `version`). */
export const TierFormModalContainer = ({ tier, trades, onClose }: TierFormModalContainerProps) => {
  const { t } = useTranslation("team");
  const { language } = useLanguage();
  const { can } = usePermissions();
  const { showNotification } = useNotifications();
  const [editedTier, setEditedTier] = useState<TierResponse | undefined>(tier);
  // Posé une fois à l'ouverture : un double appui ne crée qu'une personne.
  const clientId = useRef(crypto.randomUUID());
  const [createTier] = useTiersCreateMutation();
  const [updateTier] = useTiersUpdateMutation();
  const canEditPhone = can(PERMISSIONS_RESOURCES.TIER_PHONE, "View");
  const [wilaya, setWilaya] = useState(tier?.wilaya ?? "");
  const { data: wilayas = [] } = useReferenceWilayasQuery();
  const wilayaCode = wilayas.find((candidate) => candidate.nameFr === wilaya)?.code;
  const { data: communes = [] } = useReferenceCommunesQuery({ code: wilayaCode ?? "" }, { skip: !wilayaCode });

  const held = new Set(editedTier?.trades.map((trade) => trade.tradeId) ?? []);
  const options = trades
    .filter((trade) => trade.isActive || held.has(trade.id))
    .map((trade) => ({ value: trade.id, label: pickLocalizedName({ name: trade.nameFr, nameAr: trade.nameAr }, language) }));

  const handleSubmit = async (values: TierFormValues): Promise<unknown> => {
    try {
      if (editedTier) {
        await updateTier({ tierId: editedTier.id, updateTierRequest: toUpdateTierRequest(values, editedTier.version, canEditPhone) }).unwrap();
      } else {
        await createTier({ createTierRequest: toCreateTierRequest(values, clientId.current, canEditPhone) }).unwrap();
      }
      showNotification({ type: "success", message: editedTier ? t("tiers.updated") : t("tiers.created") });
      onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  return (
    <Modal opened onClose={onClose} title={editedTier ? t("tiers.editTitle") : t("tiers.createTitle")}>
      <TierForm
        key={editedTier?.version ?? "new"}
        mode={editedTier ? "edit" : "create"}
        initialValues={editedTier ? tierToFormValues(editedTier) : emptyTierFormValues()}
        trades={options}
        // La valeur enregistrée est le nom français (comme pour un chantier) ; l'écran arabe affiche le nom arabe.
        wilayas={wilayas.map((candidate) => ({
          value: candidate.nameFr,
          label: pickLocalizedName({ name: candidate.nameFr, nameAr: candidate.nameAr }, language),
        }))}
        communes={communes.map((commune) => commune.nameFr)}
        onWilayaChange={setWilaya}
        canEditPhone={canEditPhone}
        onSubmit={handleSubmit}
        onCancel={onClose}
        onConflictReload={setEditedTier}
      />
    </Modal>
  );
};
