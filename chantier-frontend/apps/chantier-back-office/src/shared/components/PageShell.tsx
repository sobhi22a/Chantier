import { Group, Stack, Text, Title, VisuallyHidden } from "@mantine/core";
import type { ReactNode } from "react";

import "./pageShell.style.scss";

export interface PageShellProps {
  title: string;
  /** Phrase d'aide, au-dessus du contenu. */
  description?: string;
  /** Lien de retour, au-dessus de l'en-tête. */
  back?: ReactNode;
  /** Commandes de la page, au bout de la ligne de titre. */
  actions?: ReactNode;
  children: ReactNode;
}

/**
 * Cadre commun des pages du back-office : onglet du navigateur et contenu. Le titre visible est celui de l'en-tête de
 * l'application ; le titre de niveau 1 reste dans la page, masqué à l'écran, pour les lecteurs d'écran.
 * Une aide et des commandes éventuelles forment une ligne au-dessus du contenu.
 */
export const PageShell = ({ title, description, back, actions, children }: PageShellProps) => (
  <Stack gap="md" className="app-page">
    <title>{title}</title>
    {back}
    <VisuallyHidden>
      <Title order={1}>{title}</Title>
    </VisuallyHidden>
    {description || actions ? (
      <Group justify="space-between" align="center" wrap="wrap">
        {description ? <Text c="dimmed">{description}</Text> : <span />}
        {actions}
      </Group>
    ) : null}
    {children}
  </Stack>
);
