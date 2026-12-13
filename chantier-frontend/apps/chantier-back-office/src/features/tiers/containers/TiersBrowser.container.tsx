import { Button, Group, Paper, Select, Stack, Table, Text, TextInput } from "@mantine/core";
import { useDebouncedCallback } from "@mantine/hooks";
import { IconMapPin, IconPhone, IconPlus, IconSearch } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useTiersActivateMutation,
  useTiersDeactivateMutation,
  useTiersListQuery,
  useTradesListQuery,
  type TierResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { Ltr, pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { PagedFooter } from "../../../shared/components/PagedFooter";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { ActiveStateBadge } from "../../catalog/components/ActiveStateBadge.component";
import { TradeBadges } from "../components/TradeBadges.component";
import { TierFormModalContainer } from "./TierFormModal.container";
import "../components/tiers.style.scss";

export const TIERS_PAGE_SIZE = 20;
const SEARCH_DEBOUNCE_MS = 300;

/** Initiales (deux lettres au plus) pour la pastille de la personne. */
const initialsOf = (fullName: string) =>
  fullName
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => Array.from(part)[0]?.toUpperCase() ?? "")
    .join("");

/** Ouvriers et intervenants : recherche, métier et état dans l'URL, pagination côté serveur. */
export const TiersBrowserContainer = () => {
  const { t } = useTranslation(["team", "common"]);
  const { language } = useLanguage();
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const { params, update, page } = useUrlFilters();
  const [editing, setEditing] = useState<TierResponse | "new" | null>(null);
  const [toggling, setToggling] = useState<TierResponse | null>(null);
  const [activate, { isLoading: isActivating }] = useTiersActivateMutation();
  const [deactivate, { isLoading: isDeactivating }] = useTiersDeactivateMutation();

  const q = params.get("q") ?? "";
  const tradeId = params.get("trade");
  const stateParam = params.get("state");
  const isActive = stateParam === "active" ? true : stateParam === "inactive" ? false : undefined;

  const [searchText, setSearchText] = useState(q);
  const updateSearch = useDebouncedCallback((value: string) => update({ q: value.trim() }), SEARCH_DEBOUNCE_MS);

  const { data, isLoading, isError, error, refetch } = useTiersListQuery({
    q: q || undefined,
    tradeId: tradeId ?? undefined,
    isActive,
    page,
    pageSize: TIERS_PAGE_SIZE,
  });
  const { data: trades } = useTradesListQuery({ includeInactive: true });

  const showPhone = can(PERMISSIONS_RESOURCES.TIER_PHONE, "View");
  const canUpdate = can(PERMISSIONS_RESOURCES.TIERS, "Update");
  const hasFilters = q !== "" || tradeId !== null || isActive !== undefined;

  const confirmToggle = async () => {
    const tier = toggling;
    if (!tier) return;
    try {
      if (tier.isActive) await deactivate({ tierId: tier.id }).unwrap();
      else await activate({ tierId: tier.id }).unwrap();
      showNotification({ type: "success", message: t(tier.isActive ? "team:tiers.deactivated" : "team:tiers.activated") });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setToggling(null);
    }
  };

  return (
    <Stack gap="md">
      <Paper withBorder radius="lg" p="md" className="tiers-toolbar">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Group align="flex-end" wrap="wrap">
          <TextInput
            label={t("team:filters.search")}
            placeholder={t("team:tiers.searchPlaceholder")}
            leftSection={<IconSearch size={16} aria-hidden />}
            value={searchText}
            onChange={(event) => {
              setSearchText(event.currentTarget.value);
              updateSearch(event.currentTarget.value);
            }}
          />
          <Select
            label={t("team:filters.trade")}
            placeholder={t("team:tiers.allTrades")}
            clearable
            searchable
            data={(trades?.items ?? []).map((trade) => ({
              value: trade.id,
              label: pickLocalizedName({ name: trade.nameFr, nameAr: trade.nameAr }, language),
            }))}
            value={tradeId}
            onChange={(value) => update({ trade: value })}
          />
          <Select
            label={t("team:filters.state")}
            placeholder={t("team:filters.allStates")}
            clearable
            data={[
              { value: "active", label: t("team:state.active") },
              { value: "inactive", label: t("team:state.inactive") },
            ]}
            value={stateParam === "active" || stateParam === "inactive" ? stateParam : null}
            onChange={(value) => update({ state: value })}
          />
        </Group>
        {can(PERMISSIONS_RESOURCES.TIERS, "Create") ? (
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("team:tiers.create")}
          </Button>
        ) : null}
      </Group>
      </Paper>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}

      {data && data.items.length === 0 ? (
        <GenericEmptyComponent
          message={hasFilters ? t("team:tiers.noResults") : t("team:tiers.empty")}
          action={
            hasFilters ? (
              <Button
                variant="default"
                onClick={() => {
                  setSearchText("");
                  update({ q: null, trade: null, state: null });
                }}
              >
                {t("team:filters.reset")}
              </Button>
            ) : undefined
          }
        />
      ) : null}

      {data && data.items.length > 0 ? (
        <>
            <Table.ScrollContainer minWidth={900}>
              <Table className="tiers-table" verticalSpacing="sm">
                <Table.Thead>
                  <Table.Tr>
                    <Table.Th>{t("team:tiers.columns.name")}</Table.Th>
                    <Table.Th>{t("team:tiers.columns.trades")}</Table.Th>
                    <Table.Th>{t("team:tiers.columns.address")}</Table.Th>
                    {showPhone ? <Table.Th>{t("team:tiers.columns.phone")}</Table.Th> : null}
                    <Table.Th>{t("team:tiers.columns.state")}</Table.Th>
                    {canUpdate ? <Table.Th>{t("team:tiers.columns.actions")}</Table.Th> : null}
                  </Table.Tr>
                </Table.Thead>
                <Table.Tbody>
                  {data.items.map((tier) => {
                    const address = [tier.address, tier.commune, tier.wilaya].filter(Boolean).join(", ");
                    return (
                      <Table.Tr key={tier.id} data-inactive={tier.isActive ? undefined : ""}>
                        <Table.Td>
                          <div className="tier-person">
                            <span className="tier-avatar" aria-hidden>
                              {initialsOf(tier.fullName)}
                            </span>
                            <Text className="tier-person__name">
                              <bdi>{tier.fullName}</bdi>
                            </Text>
                          </div>
                        </Table.Td>
                        <Table.Td>
                          <TradeBadges trades={tier.trades} />
                        </Table.Td>
                        <Table.Td>
                          <div className={address ? "tier-line" : "tier-line tier-line--empty"}>
                            <IconMapPin size={16} aria-hidden />
                            <bdi>{address || t("team:tiers.noAddress")}</bdi>
                          </div>
                        </Table.Td>
                        {showPhone ? (
                          <Table.Td>
                            <div className={tier.phone ? "tier-line" : "tier-line tier-line--empty"}>
                              <IconPhone size={16} aria-hidden />
                              {tier.phone ? <Ltr>{tier.phone}</Ltr> : t("team:tiers.noPhone")}
                            </div>
                          </Table.Td>
                        ) : null}
                        <Table.Td>
                          <ActiveStateBadge isActive={tier.isActive} />
                        </Table.Td>
                        {canUpdate ? (
                          <Table.Td>
                            <Group gap="xs" wrap="nowrap">
                              <Button variant="default" size="compact-md" aria-label={t("team:tiers.edit", { name: tier.fullName })} onClick={() => setEditing(tier)}>
                                {t("common:actions.edit")}
                              </Button>
                              <Button
                                variant="subtle"
                                color={tier.isActive ? "red" : "green"}
                                size="compact-md"
                                aria-label={t(tier.isActive ? "team:tiers.deactivate" : "team:tiers.activate", { name: tier.fullName })}
                                onClick={() => setToggling(tier)}
                              >
                                {t(tier.isActive ? "common:actions.deactivate" : "common:actions.activate")}
                              </Button>
                            </Group>
                          </Table.Td>
                        ) : null}
                      </Table.Tr>
                    );
                  })}
                </Table.Tbody>
              </Table>
            </Table.ScrollContainer>
          <PagedFooter
            totalCount={data.totalCount}
            pageSize={data.pageSize}
            page={page}
            onChange={(value) => update({ page: value > 1 ? String(value) : null })}
          />
        </>
      ) : null}

      {editing ? (
        <TierFormModalContainer tier={editing === "new" ? undefined : editing} trades={trades?.items ?? []} onClose={() => setEditing(null)} />
      ) : null}

      <GenericConfirmDialogComponent
        opened={toggling !== null}
        title={t(toggling?.isActive ? "team:tiers.deactivateTitle" : "team:tiers.activateTitle")}
        message={t(toggling?.isActive ? "team:tiers.deactivateMessage" : "team:tiers.activateMessage", { name: toggling?.fullName ?? "" })}
        confirmLabel={t(toggling?.isActive ? "common:actions.deactivate" : "common:actions.activate")}
        danger={toggling?.isActive === true}
        loading={isActivating || isDeactivating}
        onConfirm={() => void confirmToggle()}
        onCancel={() => setToggling(null)}
      />
    </Stack>
  );
};
