import { useTranslation } from "react-i18next";

export type ReasonList = "noProof" | "expenseCancellation" | "fundingDispute" | "expenseRejection";

/**
 * Libellé d'un motif des listes du serveur (`GET /settings/cash`, ensemble ouvert) : traduit si le client le connaît, sinon le code
 * lui-même. Chaque liste a ses libellés : « Doublon » ne veut pas dire la même chose pour une annulation et un rejet.
 */
export const useReasonLabel = () => {
  const { t, i18n } = useTranslation("cash");
  return (list: ReasonList, code: string | null | undefined): string => {
    if (!code) return "";
    const key = `reasons.${list}.${code}`;
    return i18n.exists(`cash:${key}`) ? (i18n.t as unknown as (key: string, options: { ns: string }) => string)(key, { ns: "cash" }) : (t("reasons.unknown", { code }));
  };
};
