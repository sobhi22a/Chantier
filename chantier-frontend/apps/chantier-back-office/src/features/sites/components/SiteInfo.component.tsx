import { SimpleGrid, Text } from "@mantine/core";
import {
  IconBriefcase,
  IconBuilding,
  IconCalendarDue,
  IconCalendarEvent,
  IconCash,
  IconCategory,
  IconCurrentLocation,
  IconFileText,
  IconHash,
  IconHourglass,
  IconInfoCircle,
  IconMap,
  IconMapPin,
} from "@tabler/icons-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import type { SiteResponse } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, formatNumber, Ltr, pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";

import { useSiteTypes } from "../containers/useSiteTypes";
import { SectionCard } from "./SectionCard.component";

const ICON = { size: 20, stroke: 1.7, "aria-hidden": true } as const;

const Field = ({ label, icon, highlight, children }: { label: string; icon: ReactNode; highlight?: boolean; children: ReactNode }) => (
  <div className="site-field" data-highlight={highlight || undefined}>
    <Text component="dt" size="sm" c="dimmed">
      <span className="site-icon site-field__icon">{icon}</span>
      {label}
    </Text>
    <Text component="dd" m={0} fw={700}>
      {children}
    </Text>
  </div>
);

const FieldGrid = ({ children }: { children: ReactNode }) => (
  <SimpleGrid component="dl" cols={{ base: 1, sm: 2, md: 3 }} spacing="md" m={0}>
    {children}
  </SimpleGrid>
);

/**
 * Informations et marché d'un chantier. Les valeurs calculées (fin contractuelle) viennent du serveur ; le montant
 * n'existe que si le serveur l'a envoyé (CT-20) : sans permission, la ligne n'est pas affichée du tout.
 */
export const SiteInfo = ({ site }: { site: SiteResponse }) => {
  const { t } = useTranslation(["sites", "common"]);
  const { nameOf: siteTypeName } = useSiteTypes();
  const { language } = useLanguage();
  const toBeDefined = t("sites:detail.toBeDefined");
  const odsDate = formatDateOnly(site.odsDate);
  const contractualEnd = formatDateOnly(site.contractualEndDate);
  const hasAmount = site.contractAmount !== undefined && site.contractAmount !== null;
  const coordinates =
    site.latitude !== null && site.longitude !== null
      ? [site.latitude, site.longitude].map((value) => formatNumber(value, { maximumFractionDigits: 6 })).join(" ; ")
      : null;

  return (
    <>
      <SectionCard id="site-general" title={t("sites:detail.sections.general")} icon={<IconInfoCircle {...ICON} />}>
        <FieldGrid>
          <Field label={t("sites:detail.fields.code")} icon={<IconHash {...ICON} />}>
            <Ltr>{site.code}</Ltr>
          </Field>
          <Field label={t("sites:detail.fields.name")} icon={<IconBuilding {...ICON} />}>
            {pickLocalizedName(site, language)}
          </Field>
          <Field label={t("sites:detail.fields.type")} icon={<IconCategory {...ICON} />}>
            {siteTypeName(site.type)}
          </Field>
          <Field label={t("sites:detail.fields.wilaya")} icon={<IconMap {...ICON} />}>
            {site.wilaya}
          </Field>
          <Field label={t("sites:detail.fields.commune")} icon={<IconMapPin {...ICON} />}>
            {site.commune}
          </Field>
          <Field label={t("sites:detail.fields.owner")} icon={<IconBriefcase {...ICON} />}>
            {site.owner}
          </Field>
          {coordinates ? (
            <Field label={t("sites:detail.fields.coordinates")} icon={<IconCurrentLocation {...ICON} />}>
              <Ltr>{coordinates}</Ltr>
            </Field>
          ) : null}
        </FieldGrid>
      </SectionCard>

      <SectionCard id="site-contract" title={t("sites:detail.sections.contract")} icon={<IconFileText {...ICON} />}>
        <FieldGrid>
          <Field label={t("sites:detail.fields.contractNumber")} icon={<IconHash {...ICON} />}>
            {site.contractNumber ? <Ltr>{site.contractNumber}</Ltr> : toBeDefined}
          </Field>
          {hasAmount ? (
            <Field label={t("sites:detail.fields.contractAmount")} icon={<IconCash {...ICON} />} highlight>
              <Ltr>{formatAmount(site.contractAmount as number)}</Ltr>
            </Field>
          ) : null}
          <Field label={t("sites:detail.fields.delay")} icon={<IconHourglass {...ICON} />}>
            {site.delayDays ? t("common:units.day", { count: site.delayDays }) : toBeDefined}
          </Field>
          <Field label={t("sites:detail.fields.odsDate")} icon={<IconCalendarEvent {...ICON} />}>
            {odsDate ? <Ltr>{odsDate}</Ltr> : toBeDefined}
          </Field>
          <Field label={t("sites:detail.fields.contractualEnd")} icon={<IconCalendarDue {...ICON} />} highlight>
            {contractualEnd ? <Ltr>{contractualEnd}</Ltr> : toBeDefined}
          </Field>
        </FieldGrid>
      </SectionCard>
    </>
  );
};
