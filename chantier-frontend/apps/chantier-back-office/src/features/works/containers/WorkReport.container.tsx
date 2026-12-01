import { Anchor, Group, Paper, SegmentedControl, Stack, Table, Text, Title } from "@mantine/core";
import { MonthPickerInput } from "@mantine/dates";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import { useApiErrorMessage, useWorkTasksReportQuery, type Quantity } from "@chantier-frontend/api-core";
import { pickLocalizedName, QuantityText, todayDateOnly, useLanguage } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { siteWorkPath } from "../../../app/providers/router/navigationRoutes";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";

const ALL = "all";
const MONTH_PATTERN = /^\d{4}-(0[1-9]|1[0-2])$/;

/** Totaux par unité : le serveur ne mélange jamais des unités différentes. */
const Totals = ({ totals }: { totals: readonly Quantity[] }) => (
  <Group gap="md" component="span">
    {totals.map((total) => (
      <Text key={total.unit} component="span" fw={700}>
        <QuantityText quantity={total} />
      </Text>
    ))}
  </Group>
);

/** Travail réalisé par ouvrier, pour un mois (`?period=2026-11`, mois courant par défaut) ou tout le chantier (`?period=all`). */
export const WorkReportContainer = ({ siteId }: { siteId: string }) => {
  const { t } = useTranslation("team");
  const { language } = useLanguage();
  const { describe } = useApiErrorMessage();
  const { params, update } = useUrlFilters();

  const currentMonth = todayDateOnly().slice(0, 7);
  const period = params.get("period");
  const wholeSite = period === ALL;
  const month = period && MONTH_PATTERN.test(period) ? period : currentMonth;

  const { data, isFetching, isError, error, refetch } = useWorkTasksReportQuery({ siteId, month: wholeSite ? undefined : month });

  return (
    <Stack gap="md">
      <Group align="flex-end" wrap="wrap">
        <SegmentedControl
          aria-label={t("report.period")}
          data={[
            { value: "month", label: t("report.oneMonth") },
            { value: ALL, label: t("report.wholeSite") },
          ]}
          value={wholeSite ? ALL : "month"}
          onChange={(value) => update({ period: value === ALL ? ALL : month })}
        />
        {wholeSite ? null : (
          <MonthPickerInput
            label={t("report.month")}
            valueFormat="MM/YYYY"
            maxDate={todayDateOnly()}
            value={`${month}-01`}
            onChange={(value) => update({ period: value ? value.slice(0, 7) : null })}
            miw={160}
          />
        )}
      </Group>
      <Text size="sm" c="dimmed">
        {t("report.help")}
      </Text>

      {isFetching && !data ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.workers.length === 0 ? <GenericEmptyComponent message={t("report.empty")} /> : null}

      {data?.workers.map((worker) => (
        <Paper key={worker.tierId} withBorder p="md" component="section" aria-label={worker.fullName}>
          <Group justify="space-between" mb="sm" wrap="wrap">
            <Title order={2} size="h4">
              <bdi>{worker.fullName}</bdi>
            </Title>
            <Anchor
              component={Link}
              aria-label={t("report.detailsLabel", { name: worker.fullName })}
              to={siteWorkPath(siteId, { worker: worker.tierId, ...(wholeSite ? {} : { month }) })}
            >
              {t("report.details")}
            </Anchor>
          </Group>
          <Table.ScrollContainer minWidth={560}>
            <Table>
              <Table.Thead>
                <Table.Tr>
                  <Table.Th>{t("report.columns.trade")}</Table.Th>
                  <Table.Th>{t("report.columns.quantity")}</Table.Th>
                  <Table.Th>{t("report.columns.accepted")}</Table.Th>
                  <Table.Th>{t("report.columns.tasks")}</Table.Th>
                  <Table.Th>{t("report.columns.zones")}</Table.Th>
                </Table.Tr>
              </Table.Thead>
              <Table.Tbody>
                {worker.lines.map((line) => (
                  <Table.Tr key={`${line.tradeId}-${line.quantity.unit}`}>
                    <Table.Td>
                      <bdi>{pickLocalizedName({ name: line.tradeNameFr, nameAr: line.tradeNameAr }, language)}</bdi>
                    </Table.Td>
                    <Table.Td fw={700}>
                      <QuantityText quantity={line.quantity} />
                    </Table.Td>
                    <Table.Td>
                      <QuantityText quantity={line.acceptedQuantity} />
                    </Table.Td>
                    <Table.Td>{line.taskCount}</Table.Td>
                    <Table.Td>{line.zoneCount}</Table.Td>
                  </Table.Tr>
                ))}
              </Table.Tbody>
              <Table.Tfoot>
                <Table.Tr>
                  <Table.Th>{t("report.total")}</Table.Th>
                  <Table.Td>
                    <Totals totals={worker.totals} />
                  </Table.Td>
                  <Table.Td />
                  <Table.Td>{worker.taskCount}</Table.Td>
                  <Table.Td>{worker.zoneCount}</Table.Td>
                </Table.Tr>
              </Table.Tfoot>
            </Table>
          </Table.ScrollContainer>
        </Paper>
      ))}

      {data && data.workers.length > 0 ? (
        <Paper withBorder p="md">
          <Group justify="space-between" wrap="wrap">
            <Text fw={700}>{t("report.grandTotal")}</Text>
            <Totals totals={data.totals} />
          </Group>
        </Paper>
      ) : null}
    </Stack>
  );
};
