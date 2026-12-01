import { createContext, useContext } from "react";
import { useTranslation } from "react-i18next";

import { pickLocalizedName } from "./localizedName";
import { useLanguage } from "./useLanguage";
import { isBuiltInRoomType } from "./zoneLabelParts";

/** Un type de local tel que tenu par le serveur. */
export interface RoomTypeName {
  code: string;
  nameFr: string;
  nameAr: string | null;
  isActive: boolean;
}

/** Liste des types de local, fournie par l'application. Vide : seuls les types de départ sont connus. */
export const RoomTypesContext = createContext<readonly RoomTypeName[]>([]);

export const useRoomTypes = () => useContext(RoomTypesContext);

/** Nom affiché d'un type de local : celui de la liste, sinon la traduction embarquée, sinon le code. */
export const useRoomTypeName = (): ((code: string) => string) => {
  const types = useRoomTypes();
  const { t } = useTranslation("sites");
  const { language } = useLanguage();

  return (code: string) => {
    const known = types.find((type) => type.code === code);
    if (known) return pickLocalizedName({ name: known.nameFr, nameAr: known.nameAr }, language);
    return isBuiltInRoomType(code) ? t(`roomTypes.${code}`) : code;
  };
};
