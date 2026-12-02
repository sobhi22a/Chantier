import arAuth from "./locales/ar/auth.json";
import arCash from "./locales/ar/cash.json";
import arCatalog from "./locales/ar/catalog.json";
import arCommon from "./locales/ar/common.json";
import arErrors from "./locales/ar/errors.json";
import arMaterials from "./locales/ar/materials.json";
import arSites from "./locales/ar/sites.json";
import arTeam from "./locales/ar/team.json";
import frAuth from "./locales/fr/auth.json";
import frCash from "./locales/fr/cash.json";
import frCatalog from "./locales/fr/catalog.json";
import frCommon from "./locales/fr/common.json";
import frErrors from "./locales/fr/errors.json";
import frMaterials from "./locales/fr/materials.json";
import frSites from "./locales/fr/sites.json";
import frTeam from "./locales/fr/team.json";

export const NAMESPACES = ["common", "auth", "sites", "errors", "materials", "catalog", "team", "cash"] as const;
export type Namespace = (typeof NAMESPACES)[number];

/** Le français fait référence pour les types des clés ; l'arabe doit avoir les mêmes clés (test de parité). */
export const resourcesFr = {
  common: frCommon,
  auth: frAuth,
  sites: frSites,
  errors: frErrors,
  materials: frMaterials,
  catalog: frCatalog,
  team: frTeam,
  cash: frCash,
} as const;
export const resourcesAr = {
  common: arCommon,
  auth: arAuth,
  sites: arSites,
  errors: arErrors,
  materials: arMaterials,
  catalog: arCatalog,
  team: arTeam,
  cash: arCash,
} as const;

export const resources = {
  fr: resourcesFr,
  ar: resourcesAr,
} as const;
