import { z } from "zod";

import type { CreateTierRequest, TierResponse, UpdateTierRequest } from "@chantier-frontend/api-core";

/** Format algérien : 05, 06 ou 07 suivi de 8 chiffres, espaces facultatifs. Le serveur reste juge. */
const PHONE_PATTERN = /^0[5-7](?:\s?\d){8}$/;

export const tierFormSchema = z.object({
  fullName: z.string().trim().min(1, "team:tiers.nameRequired").max(150, "team:tiers.nameRequired"),
  phone: z.string().trim().refine((value) => value === "" || PHONE_PATTERN.test(value), "errors:FIELD_INVALID"),
  wilaya: z.string(),
  commune: z.string().trim().max(100, "errors:FIELD_INVALID"),
  address: z.string().trim().max(200, "errors:FIELD_INVALID"),
  note: z.string().trim().max(500, "errors:FIELD_INVALID"),
  tradeIds: z.array(z.string()).min(1, "team:tiers.tradeRequired"),
});

export type TierFormValues = z.infer<typeof tierFormSchema>;

export const emptyTierFormValues = (): TierFormValues => ({
  fullName: "",
  phone: "",
  wilaya: "",
  commune: "",
  address: "",
  note: "",
  tradeIds: [],
});

export const tierToFormValues = (tier: TierResponse): TierFormValues => ({
  fullName: tier.fullName,
  phone: tier.phone ?? "",
  wilaya: tier.wilaya ?? "",
  commune: tier.commune ?? "",
  address: tier.address ?? "",
  note: tier.note ?? "",
  tradeIds: tier.trades.map((trade) => trade.tradeId),
});

const optional = (value: string) => (value.trim() === "" ? null : value.trim());

/** Le téléphone n'est envoyé que si l'utilisateur peut le voir. */
const toBody = (values: TierFormValues, includePhone: boolean) => ({
  fullName: values.fullName.trim(),
  wilaya: optional(values.wilaya),
  // Une commune n'existe qu'avec sa wilaya.
  commune: values.wilaya === "" ? null : optional(values.commune),
  address: optional(values.address),
  note: optional(values.note),
  tradeIds: values.tradeIds,
  ...(includePhone ? { phone: optional(values.phone) } : {}),
});

export const toCreateTierRequest = (values: TierFormValues, clientId: string, includePhone: boolean): CreateTierRequest => ({
  clientId,
  ...toBody(values, includePhone),
});

export const toUpdateTierRequest = (values: TierFormValues, version: string, includePhone: boolean): UpdateTierRequest => ({
  version,
  ...toBody(values, includePhone),
});
