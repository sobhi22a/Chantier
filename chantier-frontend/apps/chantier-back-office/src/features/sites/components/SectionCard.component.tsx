import { Group, Paper, Title } from "@mantine/core";
import type { ReactNode } from "react";

export interface SectionCardProps {
  /** Identifiant du titre : la section est nommée par lui. */
  id: string;
  title: string;
  icon: ReactNode;
  /** Commandes de la section, placées au bout de la ligne de titre. */
  actions?: ReactNode;
  children: ReactNode;
}

/** Carte d'une rubrique de la fiche chantier : bandeau de titre avec pictogramme, puis le contenu. */
export const SectionCard = ({ id, title, icon, actions, children }: SectionCardProps) => (
  <Paper withBorder radius="lg" component="section" aria-labelledby={id} className="site-card">
    <Group className="site-card__header" justify="space-between" wrap="wrap" px="lg" py="sm">
      <Group gap="sm" wrap="nowrap">
        <span className="site-icon site-icon--dark">{icon}</span>
        <Title order={2} size="h4" id={id}>
          {title}
        </Title>
      </Group>
      {actions}
    </Group>
    <div className="site-card__body">{children}</div>
  </Paper>
);
