import type { MaterialRequestResponse, PurchaseOrderDetailResponse } from "@chantier-frontend/api-core";

import { ATTACHABLE_STATUSES } from "../components/DeliveryRequestSelect.component";

/** Lignes d'un bon qui attendent encore une livraison (« Tout livré » les pré-remplit avec leur reste). */
export const remainingLines = (order: PurchaseOrderDetailResponse): MaterialRequestResponse[] =>
  order.lines.filter((line) => ATTACHABLE_STATUSES.includes(line.status) && (line.remainingQuantity ?? line.quantity).value > 0);

/** Indicatif de l'Algérie : un numéro local « 0550 00 00 11 » s'écrit « 213550000011 » pour WhatsApp. */
const COUNTRY_CODE = "213";
const MINIMUM_DIGITS = 8;

/** Numéro au format international sans « + », ou `null` s'il n'a pas la forme d'un numéro. */
export const whatsappNumber = (phone: string | null | undefined): string | null => {
  const text = (phone ?? "").trim();
  const digits = text.replace(/\D/g, "");
  if (digits.length < MINIMUM_DIGITS) return null;
  if (text.startsWith("+")) return digits;
  if (digits.startsWith("00")) return digits.slice(2);
  return digits.startsWith("0") ? `${COUNTRY_CODE}${digits.slice(1)}` : digits;
};

export const whatsappLink = (number: string, text: string): string => `https://wa.me/${number}?text=${encodeURIComponent(text)}`;
