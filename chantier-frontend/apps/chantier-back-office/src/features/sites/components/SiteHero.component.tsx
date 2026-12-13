import { Group, Paper, Stack, Text, Title, VisuallyHidden } from "@mantine/core";
import { IconMapPin } from "@tabler/icons-react";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import type { SiteResponse } from "@chantier-frontend/api-core";
import { Ltr, pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";

import { SiteStatusBadge } from "./SitesTable.component";

/** Bandeau noir en tête de fiche : code, état, nom, lieu et actions du chantier. */
export const SiteHero = ({ site, actions }: { site: SiteResponse; actions: ReactNode }) => {
  const { t } = useTranslation("sites");
  const { language } = useLanguage();

  return (
    <Paper radius="lg" p="xl" className="site-hero">
      <Group justify="space-between" align="flex-end" wrap="wrap" gap="lg">
        <Stack gap="xs">
          <Group gap="sm">
            <Text fw={700} className="site-hero__code">
              <Ltr>{site.code}</Ltr>
            </Text>
            <SiteStatusBadge archived={site.archivedAt !== null} />
          </Group>
          <VisuallyHidden>
            <Title order={1}>{pickLocalizedName(site, language)}</Title>
          </VisuallyHidden>
          <Group gap={6} wrap="nowrap" className="site-hero__meta">
            <IconMapPin size={18} aria-hidden />
            <Text size="sm">
              {t(`types.${site.type}`)}
              {" · "}
              <bdi>{site.commune}</bdi>
              {" · "}
              <bdi>{site.wilaya}</bdi>
            </Text>
          </Group>
        </Stack>
        <Group gap="sm">{actions}</Group>
      </Group>
    </Paper>
  );
};
