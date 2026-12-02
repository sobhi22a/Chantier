import { Alert, Anchor, Button, Checkbox, Group, Select, Stack, Table, Text, VisuallyHidden } from "@mantine/core";
import { IconCircleCheck, IconInfoCircle } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useCashControlApproveBatchMutation,
  useCashControlListQuery,
  type CashExpenseResponse,
} from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, Ltr, useLanguage } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { PagedFooter } from "../../../shared/components/PagedFooter";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { ExpenseMarkBadges, ExpenseStatusBadge } from "../components/CashBadges.component";
import { isExpenseStatus } from "../types/cashTypes";
import { ExpenseDrawerContainer } from "./ExpenseDrawer.container";

/** Dépenses par page : la direction contrôle par lots, une page lisible d'un coup d'œil. */
const PAGE_SIZE = 20;
const STATUSES = ["Submitted", "NeedsInfo", "Approved", "Rejected"] as const;
const CONTROLLABLE = new Set(["Submitted", "NeedsInfo"]);

/**
 * Dépenses de tous les chefs à contrôler (CA-CAI-009.1) : les plus anciennes d'abord, jamais les siennes (le serveur les exclut). On
 * coche, on approuve par lot (une transaction par dépense : le refus de l'une n'empêche pas les autres) ; une dépense se rejette, se
 * demande à compléter ou s'ouvre depuis son tiroir. Le montant et les marques sont ceux du serveur.
 */
export const ToControlContainer = () => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const { language } = useLanguage();
  const { params, update, page } = useUrlFilters();
  const [selected, setSelected] = useState<ReadonlySet<string>>(new Set());
  const [open, setOpen] = useState<{ boxId: string; expenseId: string } | null>(null);
  const [approveBatch, batchState] = useCashControlApproveBatchMutation();

  const statusParam = params.get("status");
  const status = statusParam !== null && isExpenseStatus(statusParam) && statusParam !== "Cancelled" ? statusParam : "Submitted";
  const { data, isLoading, isError, error, refetch, isFetching } = useCashControlListQuery({ status, page, pageSize: PAGE_SIZE, sort: "date" });

  const rows = data?.items ?? [];
  const controllable = rows.filter((expense) => CONTROLLABLE.has(expense.status));
  const picked = controllable.filter((expense) => selected.has(expense.id));
  const allPicked = controllable.length > 0 && picked.length === controllable.length;

  const toggle = (id: string) =>
    setSelected((previous) => {
      const next = new Set(previous);
      if (next.has(id)) next.delete(id);
      else next.add(id);
      return next;
    });

  const approveSelected = async () => {
    try {
      const { results } = await approveBatch({
        approveCashExpensesRequest: { items: picked.map((expense) => ({ expenseId: expense.id, version: expense.version })) },
      }).unwrap();
      const refused = results.filter((result) => result.status === "rejected");
      showNotification({
        type: refused.length === 0 ? "success" : "warning",
        message:
          refused.length === 0
            ? t("cash:toControl.batchDone", { n: results.length })
            : t("cash:toControl.batchPartial", { done: results.length - refused.length, refused: refused.length }),
      });
      setSelected(new Set());
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    }
  };

  const line = (expense: CashExpenseResponse) => (
    <Table.Tr key={expense.id}>
      <Table.Td>
        {CONTROLLABLE.has(expense.status) ? (
          <Checkbox
            aria-label={t("cash:toControl.pick", { number: expense.number })}
            checked={selected.has(expense.id)}
            onChange={() => toggle(expense.id)}
          />
        ) : null}
      </Table.Td>
      <Table.Td>
        <Anchor component="button" type="button" fw={700} onClick={() => setOpen({ boxId: expense.cashBoxId, expenseId: expense.id })}>
          <Ltr>{expense.siteCode} / {expense.number}</Ltr>
        </Anchor>
      </Table.Td>
      <Table.Td>
        <bdi>{expense.holderName}</bdi>
      </Table.Td>
      <Table.Td>
        <Ltr>{formatDateOnly(expense.date) ?? ""}</Ltr>
      </Table.Td>
      <Table.Td>
        <bdi>{language === "ar" && expense.categoryNameAr ? expense.categoryNameAr : expense.categoryNameFr}</bdi>
        {expense.beneficiaryName ? (
          <Text size="sm" c="dimmed">
            <bdi>{expense.beneficiaryName}</bdi>
          </Text>
        ) : null}
      </Table.Td>
      <Table.Td fw={700}>
        <Ltr>{formatAmount(expense.amount)}</Ltr>
      </Table.Td>
      <Table.Td>
        <Stack gap={4}>
          <ExpenseStatusBadge status={expense.status} />
          <ExpenseMarkBadges marks={expense.marks} />
        </Stack>
      </Table.Td>
      <Table.Td>
        <Button size="compact-md" variant="default" onClick={() => setOpen({ boxId: expense.cashBoxId, expenseId: expense.id })}>
          {t("cash:toControl.open")}
        </Button>
      </Table.Td>
    </Table.Tr>
  );

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Select
          label={t("cash:toControl.status")}
          allowDeselect={false}
          w={260}
          data={STATUSES.map((value) => ({ value, label: t(`cash:expenseStatus.${value}`) }))}
          value={status}
          onChange={(value) => {
            setSelected(new Set());
            update({ status: value === "Submitted" ? null : value });
          }}
        />
        <Button
          size="md"
          color="green"
          leftSection={<IconCircleCheck size={18} aria-hidden />}
          disabled={picked.length === 0}
          loading={batchState.isLoading}
          onClick={() => void approveSelected()}
        >
          {t("cash:toControl.approveSelected", { n: picked.length })}
        </Button>
      </Group>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && rows.length === 0 ? <GenericEmptyComponent message={t(`cash:toControl.empty.${status}`)} /> : null}

      {rows.length > 0 ? (
        <>
          <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
            {t("cash:toControl.help")}
          </Alert>
          <Table.ScrollContainer minWidth={820}>
            <Table verticalSpacing="sm" aria-busy={isFetching} aria-label={t("cash:toControl.title")}>
              <Table.Thead>
                <Table.Tr>
                  <Table.Th w={40}>
                    <Checkbox
                      aria-label={t("cash:toControl.pickAll")}
                      checked={allPicked}
                      indeterminate={picked.length > 0 && !allPicked}
                      disabled={controllable.length === 0}
                      onChange={() => setSelected(allPicked ? new Set() : new Set(controllable.map((expense) => expense.id)))}
                    />
                  </Table.Th>
                  <Table.Th>{t("cash:toControl.columns.number")}</Table.Th>
                  <Table.Th>{t("cash:toControl.columns.holder")}</Table.Th>
                  <Table.Th>{t("cash:toControl.columns.date")}</Table.Th>
                  <Table.Th>{t("cash:toControl.columns.category")}</Table.Th>
                  <Table.Th>{t("cash:toControl.columns.amount")}</Table.Th>
                  <Table.Th>{t("cash:toControl.columns.status")}</Table.Th>
                  <Table.Th>
                    <VisuallyHidden>{t("cash:toControl.columns.actions")}</VisuallyHidden>
                  </Table.Th>
                </Table.Tr>
              </Table.Thead>
              <Table.Tbody>{rows.map(line)}</Table.Tbody>
            </Table>
          </Table.ScrollContainer>
          <PagedFooter totalCount={data?.totalCount ?? 0} pageSize={PAGE_SIZE} page={page} onChange={(next) => update({ page: String(next) })} />
        </>
      ) : null}

      {open ? <ExpenseDrawerContainer boxId={open.boxId} expenseId={open.expenseId} onClose={() => setOpen(null)} /> : null}
    </Stack>
  );
};
