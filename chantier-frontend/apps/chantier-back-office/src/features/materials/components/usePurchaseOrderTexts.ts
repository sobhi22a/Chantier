import { useTranslation } from "react-i18next";

import type { MaterialRequestResponse } from "@chantier-frontend/api-core";
import { customUnitSymbol, formatNumber, isMeasureUnit, pickLocalizedName, useUnitNames, type Language, type QuantityValue } from "@chantier-frontend/i18n";

const NO_BREAK_SPACE = " ";
const LEFT_TO_RIGHT_ISOLATE = "⁦";
const POP_DIRECTIONAL_ISOLATE = "⁩";
const MAX_DECIMALS = 3;

/** Textes d'un bon de commande dans la langue choisie pour le document, qui peut différer de celle de l'écran. */
export const usePurchaseOrderTexts = (language: Language) => {
  const { i18n } = useTranslation();
  const materials = i18n.getFixedT(language, "materials");
  const common = i18n.getFixedT(language, "common") as unknown as (key: string, options?: Record<string, unknown>) => string;

  const units = useUnitNames();

  const unitName = (unit: string, value = 1): string =>
    isMeasureUnit(unit) ? (customUnitSymbol(units, unit, language === "ar") ?? common(`measureUnits.${unit}`, { count: value })) : unit;

  /** Quantité toujours avec son unité ; en arabe le nombre reste lisible de gauche à droite. */
  const quantity = (given: QuantityValue): string => {
    const digits = formatNumber(given.value ?? 0, { maximumFractionDigits: MAX_DECIMALS });
    const number = language === "ar" ? `${LEFT_TO_RIGHT_ISOLATE}${digits}${POP_DIRECTIONAL_ISOLATE}` : digits;
    return `${number}${NO_BREAK_SPACE}${unitName(given.unit ?? "", given.value ?? 1)}`;
  };

  const productName = (product: MaterialRequestResponse["product"]): string =>
    product.productId && product.name
      ? pickLocalizedName({ name: product.name, nameAr: product.nameAr ?? null }, language)
      : (product.freeName ?? materials("list.otherProduct"));

  return { unitName, quantity, productName };
};
