import type { RequestTemplateLineBody, RequestTemplateResponse } from "@chantier-frontend/api-core";
import { MEASURE_UNITS } from "@chantier-frontend/i18n";

import type { DraftLine } from "../components/RequestDraftLines.component";
import { normalizeQuantityText } from "./quantityMirror";
import { nextLineValues, type RequestFormValues } from "./requestForm.zod";
import type { RequestDetail } from "./requestTypes";

type Product = RequestDetail["product"];
type ProductName = (product: Product) => string;

const unitOf = (unit: string): RequestFormValues["unit"] => MEASURE_UNITS.find((code) => code === unit) ?? "";

/** Ligne préparée à partir d'un produit et d'une quantité ; zone, date, urgence et chantier viennent de la saisie en cours. */
export const draftLine = (
  base: RequestFormValues,
  product: Product,
  quantity: { value: number; unit: string },
  productName: ProductName,
): DraftLine => ({
  key: crypto.randomUUID(),
  productName: productName(product),
  values: {
    ...nextLineValues(base),
    productMode: product.productId ? "catalog" : "free",
    productId: product.productId ?? "",
    freeProductName: product.productId ? "" : (product.freeName ?? ""),
    quantity: String(quantity.value).replace(".", ","),
    unit: unitOf(quantity.unit),
  },
});

/** Lignes d'un modèle à ajouter : les produits désactivés sont écartés (ils ne peuvent plus être demandés), dans la limite des places. */
export const templateDrafts = (template: RequestTemplateResponse, base: RequestFormValues, room: number, productName: ProductName) => {
  const usable = template.lines.filter((line) => line.productActive);
  return {
    drafts: usable.slice(0, Math.max(0, room)).map((line) => draftLine(base, line.product, line.quantity, productName)),
    inactive: template.lines.length - usable.length,
    full: usable.length > room,
  };
};

export const toTemplateLine = (values: RequestFormValues): RequestTemplateLineBody => ({
  productId: values.productMode === "catalog" ? values.productId : null,
  freeProductName: values.productMode === "free" ? values.freeProductName.trim() : null,
  quantity: { value: Number(normalizeQuantityText(values.quantity)), unit: values.unit === "" ? null : values.unit },
});
