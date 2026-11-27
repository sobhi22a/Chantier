import { Button, Text } from "@mantine/core";
import { IconUser } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";

import type { SiteMemberResponse } from "@chantier-frontend/api-core";

import { useRoleLabel } from "../../../shared/hooks/useRoleLabel";

export interface SiteMembersListProps {
  members: readonly SiteMemberResponse[];
  /** Absent : lecture seule. */
  onRemove?: (member: SiteMemberResponse) => void;
}

/** Comptes affectés au chantier : nom et rôle, jamais de téléphone (H-17). */
export const SiteMembersList = ({ members, onRemove }: SiteMembersListProps) => {
  const { t } = useTranslation(["sites", "team"]);
  const roleLabel = useRoleLabel();

  if (members.length === 0) return <Text c="dimmed">{t("sites:detail.noMembers")}</Text>;

  return (
    <ul className="people-list">
      {members.map((member) => (
        <li key={member.userId} className="people-list__row">
          <span className="site-icon">
            <IconUser size={20} aria-hidden />
          </span>
          <div className="people-list__main">
            <Text fw={700}>
              <bdi>{member.fullName}</bdi>
            </Text>
            <Text size="sm" c="dimmed">
              {roleLabel(member.role)}
            </Text>
          </div>
          {onRemove ? (
            <Button
              variant="subtle"
              color="red"
              size="compact-sm"
              aria-label={t("team:site.remove", { name: member.fullName })}
              onClick={() => onRemove(member)}
            >
              {t("team:site.removeAction")}
            </Button>
          ) : null}
        </li>
      ))}
    </ul>
  );
};
