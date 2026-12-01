import { z } from "zod";

import type { CreateUserRequest, UpdateUserRequest, UserResponse } from "@chantier-frontend/api-core";

/** Format algérien : 05, 06 ou 07 suivi de 8 chiffres, espaces facultatifs. Le serveur reste juge. */
const PHONE_PATTERN = /^0[5-7](?:\s?\d){8}$/;

/** Lettres sans accent, chiffres et `- . _ @ +` (règle du serveur). */
const USER_NAME_PATTERN = /^[A-Za-z0-9\-._@+]{3,64}$/;

const baseShape = {
  fullName: z.string().trim().min(1, "errors:FIELD_INVALID").max(150, "errors:FIELD_INVALID"),
  roleName: z.string().min(1, "errors:FIELD_INVALID"),
  language: z.enum(["fr", "ar"]),
  phone: z.string().trim().refine((value) => value === "" || PHONE_PATTERN.test(value), "errors:FIELD_INVALID"),
};

export const createUserSchema = z.object({ ...baseShape, userName: z.string().trim().regex(USER_NAME_PATTERN, "errors:FIELD_INVALID") });

/** À la modification l'identifiant ne change pas : il n'est pas validé. */
export const updateUserSchema = z.object({ ...baseShape, userName: z.string() });

export type UserFormValues = z.infer<typeof createUserSchema>;

/** Aucun rôle par défaut (CA-004.3). */
export const emptyUserFormValues = (): UserFormValues => ({ userName: "", fullName: "", roleName: "", language: "fr", phone: "" });

export const userToFormValues = (user: UserResponse): UserFormValues => ({
  userName: user.userName,
  fullName: user.fullName,
  roleName: user.role,
  language: user.language === "ar" ? "ar" : "fr",
  phone: user.phone ?? "",
});

const toBody = (values: UserFormValues, includePhone: boolean) => ({
  fullName: values.fullName.trim(),
  roleName: values.roleName,
  language: values.language,
  ...(includePhone ? { phone: values.phone.trim() === "" ? null : values.phone.trim() } : {}),
});

export const toCreateUserRequest = (values: UserFormValues, includePhone: boolean): CreateUserRequest => ({
  userName: values.userName.trim(),
  ...toBody(values, includePhone),
});

export const toUpdateUserRequest = (values: UserFormValues, version: string, includePhone: boolean): UpdateUserRequest => ({
  version,
  ...toBody(values, includePhone),
});
