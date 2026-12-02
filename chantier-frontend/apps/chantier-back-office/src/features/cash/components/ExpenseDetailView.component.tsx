import { Group, List, Paper, SimpleGrid, Stack, Text, Title } from "@mantine/core";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";

import type { CashExpenseDetailResponse, FieldChange } from "@chantier-frontend/api-core";
import { formatAmount, formatDateOnly, formatDateTime, Ltr, pickLocalizedName, useLanguage } from "@chantier-frontend/i18n";

import { useReasonLabel } from "../containers/useReasonLabel";
import { ExpenseMarkBadges, ExpenseStatusBadge } from "./CashBadges.component";

const Field = ({ label, children }: { label: string; children: ReactNode }) => (
  <Stack gap={2}>
    <Text size="sm" c="dimmed">
      {label}
    </Text>
    <Text>{children}</Text>
  </Stack>
);

/** Valeur d'une modification de l'historique, mise en forme (jamais un identifiant : catégorie et personne se disent « modifiée »). */
const useChangeValue = () => {
  const reasonLabel = useReasonLabel();
  return (change: FieldChange, side: "old" | "new"): string | null => {
    const raw = change[side];
    if (raw === null || raw === "") return null;
    switch (change.field) {
      case "amount":
        return Number.isFinite(Number(raw)) ? formatAmount(Number(raw)) : raw;
      case "date":
        return formatDateOnly(raw) ?? raw;
      case "noProofReasonCode":
        return reasonLabel("noProof", raw);
      case "categoryId":
      case "tierId":
        return null;
      default:
        return raw;
    }
  };
};

const ExpenseHistory = ({ history }: { history: CashExpenseDetailResponse["history"] }) => {
  const { t, i18n } = useTranslation("cash");
  const changeValue = useChangeValue();
  const reasonLabel = useReasonLabel();
  const arrow = i18n.dir() === "rtl" ? "←" : "→";

  if (history.length === 0) return <Text c="dimmed">{t("detail.noHistory")}</Text>;

  return (
    <List listStyleType="none" m={0} p={0} spacing="sm" aria-label={t("detail.history")}>
      {history.map((event) => {
        const date = formatDateTime(event.occurredAt);
        const deviceDate = formatDateTime(event.deviceAt);
        return (
          <List.Item key={event.id}>
            <Stack gap={2}>
              <Text fw={600}>{t(`history.type.${event.type}`, { defaultValue: event.type })}</Text>
              <Text size="sm" c="dimmed">
                {event.actorName ? <bdi>{event.actorName}</bdi> : null}
                {event.actorName && date ? " · " : null}
                {date ? <Ltr>{date}</Ltr> : null}
              </Text>
              {event.fromStatus && event.toStatus && event.fromStatus !== event.toStatus ? (
                <Text size="sm">
                  {t(`expenseStatus.${event.fromStatus}`)} {arrow} {t(`expenseStatus.${event.toStatus}`)}
                </Text>
              ) : null}
              {event.reasonCode ? (
                <Text size="sm">
                  {t("detail.reason")} : {reasonLabel("expenseCancellation", event.reasonCode)}
                  {event.reasonNote ? ` — ${event.reasonNote}` : ""}
                </Text>
              ) : null}
              {(event.changes ?? []).map((change) => {
                const before = changeValue(change, "old");
                const after = changeValue(change, "new");
                return (
                  <Text size="sm" key={change.field}>
                    {t(`history.field.${change.field}`, { defaultValue: change.field })}
                    {before !== null || after !== null ? (
                      <>
                        {" : "}
                        <bdi>{before ?? "—"}</bdi> {arrow} <bdi>{after ?? "—"}</bdi>
                      </>
                    ) : null}
                  </Text>
                );
              })}
              {deviceDate ? (
                <Text size="xs" c="dimmed">
                  {t("detail.offlineEntry", { date: deviceDate })}
                </Text>
              ) : null}
            </Stack>
          </List.Item>
        );
      })}
    </List>
  );
};

export interface ExpenseDetailViewProps {
  expense: CashExpenseDetailResponse;
  /** Photos et leurs actions : calculées par le conteneur (droits, envoi). */
  photos: ReactNode;
}

/** Fiche d'une dépense : montant, catégorie, personne ou bénéficiaire, preuve, contrôle, annulation, photos, historique (CA-CAI-006). */
export const ExpenseDetailView = ({ expense, photos }: ExpenseDetailViewProps) => {
  const { t } = useTranslation("cash");
  const { language } = useLanguage();
  const reasonLabel = useReasonLabel();
  const category = pickLocalizedName({ name: expense.categoryNameFr, nameAr: expense.categoryNameAr }, language);
  const cancelled = expense.status === "Cancelled";

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-start" wrap="wrap">
        <Stack gap={2}>
          <Text fw={700}>
            <Ltr>
              {expense.siteCode} / {expense.number}
            </Ltr>
          </Text>
          <Text fz={28} fw={800} td={cancelled ? "line-through" : undefined}>
            <Ltr>{formatAmount(expense.amount)}</Ltr>
          </Text>
        </Stack>
        <ExpenseStatusBadge status={expense.status} />
      </Group>
      <ExpenseMarkBadges marks={expense.marks} />

      <Paper withBorder radius="md" p="md" component="section" aria-label={t("detail.fields.title")}>
        <SimpleGrid cols={{ base: 1, sm: 2 }} spacing="md">
          <Field label={t("detail.fields.date")}>
            <Ltr>{formatDateOnly(expense.date) ?? ""}</Ltr>
          </Field>
          <Field label={t("detail.fields.category")}>{category}</Field>
          {expense.beneficiaryName ? (
            <Field label={expense.tierId ? t("detail.fields.person") : t("detail.fields.beneficiary")}>
              <bdi>{expense.beneficiaryName}</bdi>
            </Field>
          ) : null}
          {expense.noProofReasonCode ? <Field label={t("detail.fields.noProof")}>{reasonLabel("noProof", expense.noProofReasonCode)}</Field> : null}
          {expense.note ? (
            <Field label={t("detail.fields.note")}>
              <bdi>{expense.note}</bdi>
            </Field>
          ) : null}
          <Field label={t("detail.fields.entered")}>
            {expense.createdByName ? <bdi>{expense.createdByName}</bdi> : "—"} · <Ltr>{formatDateTime(expense.createdAt) ?? ""}</Ltr>
          </Field>
          {expense.updatedAt ? (
            <Field label={t("detail.fields.updated")}>
              {expense.updatedByName ? <bdi>{expense.updatedByName}</bdi> : "—"} · <Ltr>{formatDateTime(expense.updatedAt) ?? ""}</Ltr>
            </Field>
          ) : null}
        </SimpleGrid>
      </Paper>

      {expense.review ? (
        <Paper withBorder radius="md" p="md" component="section" aria-label={t("detail.review")}>
          <Text fw={600}>{t("detail.review")}</Text>
          <Text size="sm">
            {expense.review.byName ? <bdi>{expense.review.byName}</bdi> : "—"} · <Ltr>{formatDateTime(expense.review.at) ?? ""}</Ltr>
          </Text>
          {expense.review.reasonCode || expense.review.note ? (
            <Text size="sm">
              {expense.review.reasonCode ? reasonLabel("expenseRejection", expense.review.reasonCode) : null}
              {expense.review.note ? (
                <>
                  {" "}
                  <bdi>{expense.review.note}</bdi>
                </>
              ) : null}
            </Text>
          ) : null}
          {expense.holderReply ? (
            <Text size="sm">
              {t("detail.reply")} : <bdi>{expense.holderReply}</bdi>
            </Text>
          ) : null}
        </Paper>
      ) : null}

      {expense.cancellation ? (
        <Paper withBorder radius="md" p="md" component="section" aria-label={t("detail.cancellation")}>
          <Text fw={600}>{t("detail.cancellation")}</Text>
          <Text size="sm">
            {expense.cancellation.byName ? <bdi>{expense.cancellation.byName}</bdi> : "—"} · <Ltr>{formatDateTime(expense.cancellation.at) ?? ""}</Ltr>
          </Text>
          <Text size="sm">
            {t("detail.reason")} : {reasonLabel("expenseCancellation", expense.cancellation.reasonCode)}
            {expense.cancellation.note ? (
              <>
                {" — "}
                <bdi>{expense.cancellation.note}</bdi>
              </>
            ) : null}
          </Text>
        </Paper>
      ) : null}

      {expense.movedTo ? (
        <Text size="sm" role="note">
          {t("detail.movedTo")} <Ltr>{expense.movedTo.siteCode} / {expense.movedTo.number}</Ltr>
        </Text>
      ) : null}
      {expense.movedFrom ? (
        <Text size="sm" role="note">
          {t("detail.movedFrom")} <Ltr>{expense.movedFrom.siteCode} / {expense.movedFrom.number}</Ltr>
        </Text>
      ) : null}

      {photos}

      <Stack gap="xs">
        <Title order={3} size="h4">
          {t("detail.history")}
        </Title>
        <ExpenseHistory history={expense.history} />
      </Stack>
    </Stack>
  );
};
