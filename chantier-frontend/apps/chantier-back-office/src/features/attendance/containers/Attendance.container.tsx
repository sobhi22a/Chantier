import { Badge, Button, Group, Select, Stack, Table, Text, TextInput, UnstyledButton } from "@mantine/core";
import { MonthPickerInput } from "@mantine/dates";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useAttendanceMonthQuery,
  type AttendanceType,
  type PayrollPersonKind,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { formatDateOnly, Ltr, todayDateOnly } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { AttendanceFormModalContainer } from "./AttendanceFormModal.container";

const MONTH_PATTERN = /^\d{4}-(0[1-9]|1[0-2])$/;

/** Couleurs foncées sur texte blanc : lisibles en plein soleil ; la lettre double la couleur. */
const COLORS: Record<AttendanceType, string> = { Absent: "red.8", HalfDay: "orange.8", Late: "blue.8" };

/** Jours du mois `AAAA-MM`, au format `AAAA-MM-JJ`. */
const daysOf = (month: string): string[] => {
  const [year, number] = month.split("-").map(Number);
  const count = new Date(Date.UTC(year ?? 0, number ?? 1, 0)).getUTCDate();
  return Array.from({ length: count }, (_, index) => `${month}-${String(index + 1).padStart(2, "0")}`);
};

/** En Algérie, le vendredi est le jour de repos : sa colonne est grisée. */
const isFriday = (date: string) => new Date(`${date}T00:00:00Z`).getUTCDay() === 5;

/** Grille du mois (dans l'URL) : une ligne par personne, une case par jour. */
export const AttendanceContainer = () => {
  const { t } = useTranslation(["team", "common"]);
  const { can } = usePermissions();
  const { describe } = useApiErrorMessage();
  const { params, update } = useUrlFilters();
  const [dialog, setDialog] = useState<{ tierId: string | null; date: string } | null>(null);
  const [search, setSearch] = useState("");

  const today = todayDateOnly();
  const currentMonth = today.slice(0, 7);
  const requested = params.get("month") ?? "";
  const month = MONTH_PATTERN.test(requested) && requested <= currentMonth ? requested : currentMonth;
  const people = params.get("people");
  const kind: PayrollPersonKind | undefined = people === "Worker" || people === "User" ? people : undefined;
  const { currentData: data, isError, error, refetch } = useAttendanceMonthQuery({ month, kind });

  const canUpdate = can(PERMISSIONS_RESOURCES.ATTENDANCE, "Update");
  const days = daysOf(month);
  const first = `${month}-01`;
  const last = days[days.length - 1] ?? first;
  const serverToday = data?.today ?? today;
  const maxDate = last < serverToday ? last : serverToday;
  const rows = data?.rows ?? [];
  const needle = search.trim().toLocaleLowerCase();
  const shown = needle ? rows.filter((row) => row.fullName.toLocaleLowerCase().includes(needle)) : rows;

  return (
    <Stack gap="md">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Group align="flex-end" wrap="wrap">
          <MonthPickerInput
            label={t("team:attendance.month")}
            valueFormat="MMMM YYYY"
            maxDate={today}
            w={220}
            value={first}
            onChange={(value) => update({ month: value ? value.slice(0, 7) : null })}
          />
          <Select
            label={t("team:payroll.people.label")}
            allowDeselect={false}
            w={220}
            data={[
              { value: "all", label: t("team:payroll.people.all") },
              { value: "Worker", label: t("team:payroll.people.Worker") },
              { value: "User", label: t("team:payroll.people.User") },
            ]}
            value={kind ?? "all"}
            onChange={(value) => update({ people: value === "all" ? null : value })}
          />
          <TextInput label={t("team:attendance.search")} w={220} value={search} onChange={(event) => setSearch(event.currentTarget.value)} />
        </Group>
        {canUpdate ? (
          <Button size="md" disabled={rows.length === 0} onClick={() => setDialog({ tierId: null, date: maxDate })}>
            {t("team:attendance.declare")}
          </Button>
        ) : null}
      </Group>

      {canUpdate ? <Text size="sm">{t("team:attendance.help")}</Text> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {!data && !isError ? <GenericLoaderComponent /> : null}
      {data && shown.length === 0 ? <GenericEmptyComponent message={t("team:attendance.empty")} /> : null}

      {shown.length > 0 ? (
        <Table.ScrollContainer minWidth={320 + days.length * 40}>
          <Table withColumnBorders horizontalSpacing={4}>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("team:attendance.columns.person")}</Table.Th>
                <Table.Th>{t("team:attendance.columns.total")}</Table.Th>
                <Table.Th>{t("team:attendance.columns.late")}</Table.Th>
                {days.map((date) => (
                  <Table.Th key={date} ta="center" bg={isFriday(date) ? "gray.2" : undefined}>
                    {Number(date.slice(8))}
                  </Table.Th>
                ))}
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {shown.map((row) => {
                const marks = new Map(row.marks.map((mark) => [mark.date, mark]));
                return (
                  <Table.Tr key={row.tierId}>
                    <Table.Td fw={700} miw={160}>
                      <bdi>{row.fullName}</bdi>
                      {row.kind === "User" ? (
                        <Badge color="blue" variant="light" ms="xs">
                          {t("team:payroll.people.userBadge")}
                        </Badge>
                      ) : null}
                    </Table.Td>
                    <Table.Td fw={700} ta="center">
                      <Ltr>{row.absenceDays}</Ltr>
                    </Table.Td>
                    <Table.Td ta="center">
                      <Ltr>{row.lateCount}</Ltr>
                    </Table.Td>
                    {days.map((date) => {
                      const mark = marks.get(date);
                      const state = mark ? t(`team:attendance.type.${mark.type}`) : t("team:attendance.present");
                      return (
                        <Table.Td key={date} p={2} bg={isFriday(date) ? "gray.2" : undefined}>
                          <UnstyledButton
                            w={36}
                            h={36}
                            display="flex"
                            style={{ alignItems: "center", justifyContent: "center", borderRadius: 4 }}
                            bg={mark ? COLORS[mark.type] : undefined}
                            c={mark ? "white" : "dimmed"}
                            fw={700}
                            disabled={!canUpdate || date > serverToday}
                            title={mark?.note ?? undefined}
                            aria-label={t("team:attendance.cell", { name: row.fullName, date: formatDateOnly(date), state })}
                            onClick={() => setDialog({ tierId: row.tierId, date })}
                          >
                            {mark ? t(`team:attendance.short.${mark.type}`) : date > serverToday ? "" : "·"}
                          </UnstyledButton>
                        </Table.Td>
                      );
                    })}
                  </Table.Tr>
                );
              })}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      ) : null}

      {dialog ? (
        <AttendanceFormModalContainer
          rows={rows}
          tierId={dialog.tierId}
          date={dialog.date}
          minDate={first}
          maxDate={maxDate}
          onClose={() => setDialog(null)}
        />
      ) : null}
    </Stack>
  );
};
