import { Button, Group, Text } from "@mantine/core";
import { useDebouncedValue } from "@mantine/hooks";
import { IconHelmet } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useSiteTiersAssignMutation,
  useSiteTiersListQuery,
  useSiteTiersRemoveMutation,
  useTiersListQuery,
  type SiteTierResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { Ltr, pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";
import { GenericConfirmDialogComponent, useNotifications } from "@chantier-frontend/user-interface";

import { TradeBadges } from "../../tiers/components/TradeBadges.component";
import { AssignPicker } from "../components/AssignPicker.component";
import { SectionCard } from "../components/SectionCard.component";

/** Ouvriers et intervenants (tiers) affectés à ce chantier, avec leurs métiers. */
export const SiteWorkersPanelContainer = ({ siteId, archived }: { siteId: string; archived: boolean }) => {
  const { t } = useTranslation(["team", "common"]);
  const { language } = useLanguage();
  const { can } = usePermissions();
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [search, setSearch] = useState("");
  const [debounced] = useDebouncedValue(search, 300);
  const [removing, setRemoving] = useState<SiteTierResponse | null>(null);
  const [assign, assignState] = useSiteTiersAssignMutation();
  const [remove, removeState] = useSiteTiersRemoveMutation();

  const canEdit = !archived && can(PERMISSIONS_RESOURCES.SITE_TIERS, "Update");
  const canPick = canEdit && can(PERMISSIONS_RESOURCES.TIERS, "View");

  const { data: workers } = useSiteTiersListQuery({ siteId });
  const { data: tiers } = useTiersListQuery({ q: debounced.trim() || undefined, isActive: true, pageSize: 50 }, { skip: !canPick });

  const assigned = new Set(workers?.items.map((worker) => worker.tierId) ?? []);
  const options = (tiers?.items ?? [])
    .filter((tier) => !assigned.has(tier.id))
    .map((tier) => ({
      value: tier.id,
      label: `${tier.fullName} — ${tier.trades.map((trade) => pickLocalizedName({ name: trade.nameFr, nameAr: trade.nameAr }, language)).join(", ")}`,
    }));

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
    <SectionCard id="site-workers" title={t("team:site.workers")} icon={<IconHelmet size={20} stroke={1.7} aria-hidden />}>
      {workers && workers.items.length === 0 ? <Text c="dimmed">{t("team:site.noWorkers")}</Text> : null}
      <ul className="people-list">
        {(workers?.items ?? []).map((worker) => (
          <li key={worker.tierId} className="people-list__row">
            <span className="site-icon">
              <IconHelmet size={20} aria-hidden />
            </span>
            <div className="people-list__main">
              <Text fw={700}>
                <bdi>{worker.fullName}</bdi>
              </Text>
              <Group gap="xs">
                <TradeBadges trades={worker.trades} />
                {worker.phone ? (
                  <Text size="sm" c="dimmed">
                    <Ltr>{worker.phone}</Ltr>
                  </Text>
                ) : null}
              </Group>
            </div>
            {canEdit ? (
              <Button
                variant="subtle"
                color="red"
                size="compact-sm"
                aria-label={t("team:site.remove", { name: worker.fullName })}
                onClick={() => setRemoving(worker)}
              >
                {t("team:site.removeAction")}
              </Button>
            ) : null}
          </li>
        ))}
      </ul>
      {canPick ? (
        <AssignPicker
          label={t("team:site.addWorker")}
          options={options}
          onSearch={setSearch}
          loading={assignState.isLoading}
          onAssign={(tierId) => run(() => assign({ siteId, tierId }).unwrap(), t("team:site.assigned"))}
        />
      ) : null}
      <GenericConfirmDialogComponent
        opened={removing !== null}
        danger
        title={t("team:site.removeTitle")}
        message={t("team:site.removeWorkerMessage", { name: removing?.fullName ?? "" })}
        confirmLabel={t("team:site.removeAction")}
        loading={removeState.isLoading}
        onCancel={() => setRemoving(null)}
        onConfirm={() => {
          if (!removing) return;
          void run(() => remove({ siteId, tierId: removing.tierId }).unwrap(), t("team:site.removed")).then(() => setRemoving(null));
        }}
      />
    </SectionCard>
  );
};
