import { Button, Checkbox, Group, Paper, Select, SimpleGrid, Stack, Title } from "@mantine/core";
import { DatePickerInput, MonthPickerInput } from "@mantine/dates";
import { IconFilterOff } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";
import { useLocation } from "react-router-dom";

import { useApiErrorMessage, useCashBoxesLedgerQuery, useCashCategoriesListQuery, type CashBoxesLedgerApiArg } from "@chantier-frontend/api-core";
import { pickLocalizedName, todayDateOnly, useLanguage } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { cashExpensePath } from "../../../app/providers/router/navigationRoutes";
import { PagedFooter } from "../../../shared/components/PagedFooter";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { LedgerList } from "../components/LedgerList.component";
import { isExpenseStatus, isLedgerStatus, LEDGER_PAGE_SIZE, LEDGER_STATUSES, type LedgerStatus } from "../types/cashTypes";

const MONTH_PATTERN = /^\d{4}-(0[1-9]|1[0-2])$/;
const DATE_PATTERN = /^\d{4}-\d{2}-\d{2}$/;
const ID_PATTERN = /^[0-9a-f-]{36}$/i;

/** Filtres du journal lus dans l'URL (lien partageable, CA-CAI-008.3) et convertis en paramètres de `GET /cash-boxes/{boxId}/ledger`. */
export const useLedgerFilters = (boxId: string) => {
  const { params, update, page } = useUrlFilters();
  const category = params.get("category");
  const status = params.get("status");
  const month = params.get("month");
  const from = params.get("from");
  const to = params.get("to");

  const state = {
    categoryId: category !== null && ID_PATTERN.test(category) ? category : null,
    status: isLedgerStatus(status) ? status : null,
    month: month !== null && MONTH_PATTERN.test(month) ? month : null,
    from: from !== null && DATE_PATTERN.test(from) ? from : null,
    to: to !== null && DATE_PATTERN.test(to) ? to : null,
    noProof: params.get("noProof") === "1",
    page,
  };
  const query: CashBoxesLedgerApiArg = {
    boxId,
    categoryId: state.categoryId ?? undefined,
    status: state.status ?? undefined,
    month: state.month ?? undefined,
    from: state.from ?? undefined,
    to: state.to ?? undefined,
    noProof: state.noProof ? true : undefined,
    page: state.page,
    pageSize: LEDGER_PAGE_SIZE,
  };
  const hasFilters = state.categoryId !== null || state.status !== null || state.month !== null || state.from !== null || state.to !== null || state.noProof;
  return { state, query, update, hasFilters };
};

export interface BoxLedgerContainerProps {
  boxId: string;
  /** Route de base d'une dépense ouverte dans son tiroir (`/cash/mine` ou `/cash/boxes`). */
  expenseBase: string;
}

/**
 * Journal d'une caisse, paginé côté serveur (CA-CAI-007.7, 008.8) : les plus récentes d'abord, solde après chaque ligne. Filtres :
 * catégorie, statut, mois, période, « sans reçu ». États vide, chargement et erreur toujours prévus.
 */
export const BoxLedgerContainer = ({ boxId, expenseBase }: BoxLedgerContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { language } = useLanguage();
  const { search } = useLocation();
  const { describe } = useApiErrorMessage();
  const { state, query, update, hasFilters } = useLedgerFilters(boxId);
  const categories = useCashCategoriesListQuery({ includeInactive: true });
  const { data, isLoading, isError, error, refetch } = useCashBoxesLedgerQuery(query);
  const statusLabel = (status: LedgerStatus): string => (isExpenseStatus(status) ? t(`cash:expenseStatus.${status}`) : t(`cash:transferStatus.${status}`));

  return (
    <Stack gap="md" component="section" aria-label={t("cash:ledger.title")}>
      <Title order={2} size="h3">
        {t("cash:ledger.title")}
      </Title>

      <Paper withBorder radius="lg" p="md" role="search" aria-label={t("cash:ledger.filters")}>
        <SimpleGrid cols={{ base: 1, xs: 2, md: 3 }} spacing="md">
          <Select
            label={t("cash:ledger.category")}
            placeholder={t("cash:ledger.allCategories")}
            clearable
            searchable
            data={(categories.data?.items ?? []).map((category) => ({ value: category.id, label: pickLocalizedName({ name: category.nameFr, nameAr: category.nameAr }, language) }))}
            value={state.categoryId}
            onChange={(value) => update({ category: value })}
          />
          <Select
            label={t("cash:ledger.status")}
            placeholder={t("cash:ledger.allStatuses")}
            clearable
            data={LEDGER_STATUSES.map((status) => ({ value: status, label: statusLabel(status) }))}
            value={state.status}
            onChange={(value) => update({ status: value })}
          />
          <MonthPickerInput
            label={t("cash:ledger.month")}
            placeholder={t("cash:ledger.allMonths")}
            clearable
            valueFormat="MMMM YYYY"
            maxDate={todayDateOnly()}
            value={state.month ? `${state.month}-01` : null}
            // Un mois et une période s'excluent : l'un remplace l'autre.
            onChange={(value) => update({ month: value ? value.slice(0, 7) : null, from: null, to: null })}
          />
          <DatePickerInput
            label={t("cash:ledger.from")}
            clearable
            valueFormat="DD/MM/YYYY"
            maxDate={state.to ?? todayDateOnly()}
            value={state.from}
            onChange={(value) => update({ from: value, month: null })}
          />
          <DatePickerInput
            label={t("cash:ledger.to")}
            clearable
            valueFormat="DD/MM/YYYY"
            minDate={state.from ?? undefined}
            maxDate={todayDateOnly()}
            value={state.to}
            onChange={(value) => update({ to: value, month: null })}
          />
          <Group align="flex-end" justify="space-between" wrap="wrap">
            <Checkbox label={t("cash:ledger.noProof")} checked={state.noProof} onChange={(event) => update({ noProof: event.currentTarget.checked ? "1" : null })} />
            {hasFilters ? (
              <Button
                variant="default"
                leftSection={<IconFilterOff size={16} aria-hidden />}
                onClick={() => update({ category: null, status: null, month: null, from: null, to: null, noProof: null })}
              >
                {t("cash:ledger.reset")}
              </Button>
            ) : null}
          </Group>
        </SimpleGrid>
      </Paper>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.items.length === 0 ? <GenericEmptyComponent message={hasFilters ? t("cash:ledger.noResults") : t("cash:ledger.empty")} /> : null}
      {data && data.items.length > 0 ? (
        <>
          <LedgerList lines={data.items} expenseHref={(line) => cashExpensePath(expenseBase, boxId, line.id, search)} />
          <PagedFooter totalCount={data.totalCount} pageSize={data.pageSize} page={state.page} onChange={(value) => update({ page: value > 1 ? String(value) : null })} />
        </>
      ) : null}
    </Stack>
  );
};
