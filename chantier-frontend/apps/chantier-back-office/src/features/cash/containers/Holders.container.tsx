import { ActionIcon, Alert, Anchor, Button, Checkbox, Group, Paper, Select, SimpleGrid, Stack, Table, Text } from "@mantine/core";
import { IconCashPlus, IconChevronDown, IconChevronRight, IconInfoCircle, IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import {
  useApiErrorMessage,
  useCashBoxesFiltersQuery,
  useCashHoldersListQuery,
  useCashSettingsGetQuery,
  type CashBoxResponse,
  type CashHolderResponse,
  type CashHolderTotals,
} from "@chantier-frontend/api-core";
import { formatAmount, formatDateTime, Ltr, useLanguage } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { cashBoxPath } from "../../../app/providers/router/navigationRoutes";
import { PagedFooter } from "../../../shared/components/PagedFooter";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { BoxMarkBadges } from "../components/CashBadges.component";
import { HOLDERS_PAGE_SIZE, siteLabel } from "../types/cashTypes";
import { FundingModalContainer } from "./FundingModal.container";
import { OpenBoxModalContainer } from "./OpenBoxModal.container";
import { useCashRights } from "./useCashRights";

const SORTS = ["holderName", "-balance"] as const;
type HolderSort = (typeof SORTS)[number];
const ID_PATTERN = /^[0-9a-f-]{36}$/i;

const Money = ({ value }: { value: number }) => <Ltr>{formatAmount(value)}</Ltr>;

const ToControl = ({ count, amount }: { count: number; amount: number }) => {
  const { t } = useTranslation("cash");
  return (
    <>
      {t("summary.toControlValue", { count })}
      {count > 0 ? (
        <>
          {" · "}
          <Money value={amount} />
        </>
      ) : null}
    </>
  );
};

const TotalsPanel = ({ totals }: { totals: CashHolderTotals }) => {
  const { t } = useTranslation("cash");
  const figure = (label: string, value: string) => (
    <Stack gap={2} key={label}>
      <Text size="sm" c="dimmed">
        {label}
      </Text>
      <Text fw={700}>
        <Ltr>{value}</Ltr>
      </Text>
    </Stack>
  );
  return (
    <Paper withBorder radius="lg" p="md" component="section" aria-label={t("holders.totals.title")}>
      <Stack gap="sm">
        <Text fw={700}>{t("holders.totals.title")}</Text>
        <SimpleGrid cols={{ base: 2, sm: 3, md: 5 }} spacing="md">
          {figure(t("holders.totals.openBoxes"), String(totals.openBoxCount))}
          {figure(t("summary.received"), formatAmount(totals.receivedAmount))}
          {figure(t("summary.returned"), formatAmount(totals.returnedAmount))}
          {figure(t("summary.spent"), formatAmount(totals.spentAmount))}
          {figure(t("summary.balance"), formatAmount(totals.balance))}
          {figure(t("summary.available"), formatAmount(totals.available))}
          {figure(t("summary.toControl"), `${t("summary.toControlValue", { count: totals.toControlCount })} · ${formatAmount(totals.toControlAmount)}`)}
          {figure(t("summary.rejected"), formatAmount(totals.rejectedAmount))}
        </SimpleGrid>
      </Stack>
    </Paper>
  );
};

const BoxRow = ({ box, canFund, onFund }: { box: CashBoxResponse; canFund: boolean; onFund: () => void }) => {
  const { t } = useTranslation("cash");
  const { language } = useLanguage();
  const last = formatDateTime(box.lastHolderOperationAt);
  return (
    <Table.Tr>
      <Table.Td>
        <Anchor component={Link} to={cashBoxPath(box.id)} fw={700} aria-label={t("holders.openBox", { box: `${box.siteCode} / ${box.number}` })}>
          <bdi>{siteLabel(box, language)}</bdi>
        </Anchor>
        <Text size="sm" c="dimmed">
          <Ltr>{box.number}</Ltr>
        </Text>
      </Table.Td>
      <Table.Td>
        <Money value={box.receivedAmount} />
      </Table.Td>
      <Table.Td>
        <Money value={box.returnedAmount} />
      </Table.Td>
      <Table.Td>
        <Money value={box.spentAmount} />
      </Table.Td>
      <Table.Td fw={700}>
        <Money value={box.balance} />
      </Table.Td>
      <Table.Td>
        <Money value={box.available} />
      </Table.Td>
      <Table.Td>
        <ToControl count={box.toControlCount} amount={box.toControlAmount} />
      </Table.Td>
      <Table.Td>
        <Money value={box.rejectedAmount} />
      </Table.Td>
      <Table.Td>
        <Stack gap={4}>
          {last ? <Ltr>{last}</Ltr> : t("summary.noOperation")}
          <BoxMarkBadges marks={box.marks} />
        </Stack>
      </Table.Td>
      <Table.Td>
        {canFund ? (
          <Button size="compact-md" variant="default" leftSection={<IconCashPlus size={16} aria-hidden />} onClick={onFund} aria-label={t("holders.fundBox", { box: `${box.siteCode} / ${box.number}` })}>
            {t("panel.fund")}
          </Button>
        ) : null}
      </Table.Td>
    </Table.Tr>
  );
};

/**
 * Caisses par chef (CA-CAI-008.1) : une ligne par chef (caisses ouvertes, reçu, rendu, dépensé, solde, disponible, à contrôler,
 * rejeté) qui se déplie en une ligne par caisse, avec la dernière opération reçue et les marques. Totaux sur tout le filtre. Un solde
 * négatif n'est jamais masqué : la ligne du chef porte la marque même quand son total est positif (CA-CAI-008.2). Tout est calculé
 * par le serveur ; filtres, tri et page sont dans l'URL.
 */
export const HoldersContainer = () => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe } = useApiErrorMessage();
  const { language } = useLanguage();
  const rights = useCashRights();
  const { params, update, page } = useUrlFilters();
  const [expanded, setExpanded] = useState<ReadonlySet<string>>(new Set());
  const [opening, setOpening] = useState(false);
  const [funding, setFunding] = useState<CashBoxResponse | null>(null);

  const siteParam = params.get("siteId");
  const siteId = siteParam !== null && ID_PATTERN.test(siteParam) ? siteParam : undefined;
  const includeClosed = params.get("closed") === "1";
  const sortParam = params.get("sort");
  const sort: HolderSort = SORTS.find((candidate) => candidate === sortParam) ?? "holderName";

  const filters = useCashBoxesFiltersQuery();
  const settings = useCashSettingsGetQuery();
  const { data, isLoading, isError, error, refetch } = useCashHoldersListQuery({ siteId, includeClosed: includeClosed || undefined, sort, page, pageSize: HOLDERS_PAGE_SIZE });

  const toggle = (holderId: string) =>
    setExpanded((previous) => {
      const next = new Set(previous);
      if (next.has(holderId)) next.delete(holderId);
      else next.add(holderId);
      return next;
    });

  // Ouvrir une caisse : réservé à la direction, et masqué quand le serveur ne l'autorise pas (réglage `Cash:AllowOpening`, A-14).
  const canOpen = rights.canManage && settings.data?.openingEnabled === true;
  const hasFilters = siteId !== undefined || includeClosed;

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Group align="flex-end" wrap="wrap" role="search" aria-label={t("cash:holders.filters")}>
          <Select
            label={t("cash:holders.site")}
            placeholder={t("cash:holders.allSites")}
            clearable
            searchable
            w={280}
            data={(filters.data?.sites ?? []).map((site) => ({ value: site.siteId, label: siteLabel({ siteCode: site.code, siteName: site.name, siteNameAr: site.nameAr }, language) }))}
            value={siteId ?? null}
            onChange={(value) => update({ siteId: value })}
          />
          <Select
            label={t("cash:holders.sort")}
            allowDeselect={false}
            w={220}
            data={SORTS.map((value) => ({ value, label: t(`cash:holders.sorts.${value}`) }))}
            value={sort}
            onChange={(value) => update({ sort: value === "holderName" ? null : value })}
          />
          <Checkbox
            label={t("cash:holders.includeClosed")}
            checked={includeClosed}
            onChange={(event) => update({ closed: event.currentTarget.checked ? "1" : null })}
            pb={6}
          />
        </Group>
        {canOpen ? (
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setOpening(true)}>
            {t("cash:holders.open")}
          </Button>
        ) : null}
      </Group>

      <Alert color="blue" variant="light" icon={<IconInfoCircle aria-hidden />}>
        {t("cash:holders.offlineReminder")}
      </Alert>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.items.length === 0 ? (
        <GenericEmptyComponent
          message={hasFilters ? t("cash:holders.noResults") : t("cash:holders.empty")}
          action={
            <Button variant="default" onClick={() => void refetch()}>
              {t("common:actions.refresh")}
            </Button>
          }
        />
      ) : null}

      {data && data.items.length > 0 ? (
        <>
          <Table.ScrollContainer minWidth={1100}>
            <Table>
              <Table.Thead>
                <Table.Tr>
                  <Table.Th>{t("cash:holders.columns.holder")}</Table.Th>
                  <Table.Th>{t("cash:holders.columns.boxes")}</Table.Th>
                  <Table.Th>{t("summary.received")}</Table.Th>
                  <Table.Th>{t("summary.returned")}</Table.Th>
                  <Table.Th>{t("summary.spent")}</Table.Th>
                  <Table.Th>{t("summary.balance")}</Table.Th>
                  <Table.Th>{t("summary.available")}</Table.Th>
                  <Table.Th>{t("summary.toControl")}</Table.Th>
                  <Table.Th>{t("summary.rejected")}</Table.Th>
                  <Table.Th>{t("cash:holders.columns.marks")}</Table.Th>
                </Table.Tr>
              </Table.Thead>
              {data.items.map((holder: CashHolderResponse) => {
                const isOpen = expanded.has(holder.holderUserId);
                return (
                  <Table.Tbody key={holder.holderUserId}>
                    <Table.Tr>
                      <Table.Td fw={700}>
                        <Group gap="xs" wrap="nowrap">
                          <ActionIcon
                            variant="subtle"
                            size="lg"
                            aria-expanded={isOpen}
                            aria-label={t(isOpen ? "cash:holders.collapse" : "cash:holders.expand", { name: holder.holderName })}
                            onClick={() => toggle(holder.holderUserId)}
                          >
                            {isOpen ? <IconChevronDown size={18} aria-hidden /> : <IconChevronRight size={18} className="rtl-flip" aria-hidden />}
                          </ActionIcon>
                          <bdi>{holder.holderName}</bdi>
                        </Group>
                      </Table.Td>
                      <Table.Td>
                        <Ltr>{holder.openBoxCount}</Ltr>
                      </Table.Td>
                      <Table.Td>
                        <Money value={holder.receivedAmount} />
                      </Table.Td>
                      <Table.Td>
                        <Money value={holder.returnedAmount} />
                      </Table.Td>
                      <Table.Td>
                        <Money value={holder.spentAmount} />
                      </Table.Td>
                      <Table.Td fw={700}>
                        <Money value={holder.balance} />
                      </Table.Td>
                      <Table.Td>
                        <Money value={holder.available} />
                      </Table.Td>
                      <Table.Td>
                        <ToControl count={holder.toControlCount} amount={holder.toControlAmount} />
                      </Table.Td>
                      <Table.Td>
                        <Money value={holder.rejectedAmount} />
                      </Table.Td>
                      <Table.Td>
                        <BoxMarkBadges marks={holder.marks} />
                      </Table.Td>
                    </Table.Tr>
                    {isOpen ? (
                      <Table.Tr>
                        <Table.Td colSpan={10} p={0}>
                          <Paper bg="var(--mantine-color-gray-0)" p="sm" radius={0} aria-label={t("cash:holders.boxesOf", { name: holder.holderName })} component="section">
                            <Table>
                              <Table.Thead>
                                <Table.Tr>
                                  <Table.Th>{t("cash:holders.columns.site")}</Table.Th>
                                  <Table.Th>{t("summary.received")}</Table.Th>
                                  <Table.Th>{t("summary.returned")}</Table.Th>
                                  <Table.Th>{t("summary.spent")}</Table.Th>
                                  <Table.Th>{t("summary.balance")}</Table.Th>
                                  <Table.Th>{t("summary.available")}</Table.Th>
                                  <Table.Th>{t("summary.toControl")}</Table.Th>
                                  <Table.Th>{t("summary.rejected")}</Table.Th>
                                  <Table.Th>{t("summary.lastOperation")}</Table.Th>
                                  <Table.Th>{t("cash:holders.columns.actions")}</Table.Th>
                                </Table.Tr>
                              </Table.Thead>
                              <Table.Tbody>
                                {holder.boxes.map((box) => (
                                  <BoxRow
                                    key={box.id}
                                    box={box}
                                    canFund={rights.canFund(box) && !box.marks.includes("HolderDisabled")}
                                    onFund={() => setFunding(box)}
                                  />
                                ))}
                              </Table.Tbody>
                            </Table>
                          </Paper>
                        </Table.Td>
                      </Table.Tr>
                    ) : null}
                  </Table.Tbody>
                );
              })}
            </Table>
          </Table.ScrollContainer>
          <TotalsPanel totals={data.totals} />
          <PagedFooter totalCount={data.totalCount} pageSize={data.pageSize} page={page} onChange={(value) => update({ page: value > 1 ? String(value) : null })} />
        </>
      ) : null}

      {opening ? <OpenBoxModalContainer onClose={() => setOpening(false)} /> : null}
      {funding ? <FundingModalContainer box={funding} onClose={() => setFunding(null)} /> : null}
    </Stack>
  );
};
