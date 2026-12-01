import { useDebouncedValue } from "@mantine/hooks";
import { IconUsers } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useSiteMembersAssignMutation,
  useSiteMembersListQuery,
  useSiteMembersRemoveMutation,
  useUsersListQuery,
  type SiteMemberResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { GenericConfirmDialogComponent, useNotifications } from "@chantier-frontend/user-interface";

import { useRoleLabel } from "../../../shared/hooks/useRoleLabel";
import { AssignPicker } from "../components/AssignPicker.component";
import { SectionCard } from "../components/SectionCard.component";
import { SiteMembersList } from "../components/SiteMembersList.component";

/** « Personnes affectées » : les comptes qui voient ce chantier (US-SOCLE-005). */
export const SiteMembersPanelContainer = ({ siteId, archived }: { siteId: string; archived: boolean }) => {
  const { t } = useTranslation(["sites", "team", "common"]);
  const { can } = usePermissions();
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const roleLabel = useRoleLabel();
  const [search, setSearch] = useState("");
  const [debounced] = useDebouncedValue(search, 300);
  const [removing, setRemoving] = useState<SiteMemberResponse | null>(null);
  const [assign, assignState] = useSiteMembersAssignMutation();
  const [remove, removeState] = useSiteMembersRemoveMutation();

  const canEdit = !archived && can(PERMISSIONS_RESOURCES.SITE_MEMBERS, "Update");
  const canPick = canEdit && can(PERMISSIONS_RESOURCES.USERS, "View");

  const { data: members } = useSiteMembersListQuery({ siteId });
  const { data: users } = useUsersListQuery({ q: debounced.trim() || undefined, isActive: true, pageSize: 50 }, { skip: !canPick });

  const assigned = new Set(members?.items.map((member) => member.userId) ?? []);
  const options = (users?.items ?? [])
    .filter((user) => !assigned.has(user.id))
    .map((user) => ({ value: user.id, label: `${user.fullName} — ${roleLabel(user.role)}` }));

  const run = async (action: () => Promise<unknown>, successMessage: string): Promise<boolean> => {
    try {
      await action();
      showNotification({ type: "success", message: successMessage });
      return true;
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
      return false;
    }
  };

  return (
    <SectionCard id="site-members" title={t("sites:detail.sections.members")} icon={<IconUsers size={20} stroke={1.7} aria-hidden />}>
      <SiteMembersList members={members?.items ?? []} onRemove={canEdit ? setRemoving : undefined} />
      {canPick ? (
        <AssignPicker
          label={t("team:site.addMember")}
          options={options}
          onSearch={setSearch}
          loading={assignState.isLoading}
          onAssign={(userId) => run(() => assign({ siteId, userId }).unwrap(), t("team:site.assigned"))}
        />
      ) : null}
      <GenericConfirmDialogComponent
        opened={removing !== null}
        danger
        title={t("team:site.removeTitle")}
        message={t("team:site.removeMemberMessage", { name: removing?.fullName ?? "" })}
        confirmLabel={t("team:site.removeAction")}
        loading={removeState.isLoading}
        onCancel={() => setRemoving(null)}
        onConfirm={() => {
          if (!removing) return;
          void run(() => remove({ siteId, userId: removing.userId }).unwrap(), t("team:site.removed")).then(() => setRemoving(null));
        }}
      />
    </SectionCard>
  );
};
