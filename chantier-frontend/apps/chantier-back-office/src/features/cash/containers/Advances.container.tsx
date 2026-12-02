import { Alert, Group, Stack, Table, Text, TextInput } from "@mantine/core";
import { IconInfoCircle } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useCashAdvancesForCashQuery, useCashAdvancesForPayrollQuery, type CashAdvancesResponse } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { formatAmount, Ltr, todayDateOnly } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";

const MONTH_PATTERN = /^\d{4}-(0[1-9]|1[0-2])$/;

/**
 * Avances données aux personnes avec l'argent des caisses (CA-CAI-005.4) : par personne et par chantier, sur le mois de la date de
 * la dépense. Un aide à la saisie à la main de la retenue sur la fiche de paie : rien n'est retenu automatiquement. Les avances
 * rejetées sont montrées à part ; les annulées n'existent pas.
 */
export const AdvancesContainer = () => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe } = useApiErrorMessage();
  const { can } = usePermissions();
  const { params, update } = useUrlFilters();
  const monthParam = params.get("month");
  const month = monthParam !== null && MONTH_PATTERN.test(monthParam) ? monthParam : todayDateOnly().slice(0, 7);
  const search = params.get("q") ?? "";

  // La paie voit toutes les caisses ; la direction et les titulaires, celles qu'ils voient.
  const forPayroll = can(PERMISSIONS_RESOURCES.PAYROLL, "View") && !can("CashBoxes.ViewAll") && !can("CashBoxes.Use");
  const arg = { month, q: search.trim() === "" ? undefined : search.trim() };
  const cash = useCashAdvancesForCashQuery(arg, { skip: forPayroll });
  const payroll = useCashAdvancesForPayrollQuery(arg, { skip: !forPayroll });
  const { data, isLoading, isError, error, refetch } = forPayroll ? payroll : cash;
  const response: CashAdvancesResponse | undefined = data;

  return (
    <Stack gap="md">
      <Group align="flex-end" wrap="wrap">
        <TextInput
          label={t("cash:advances.month")}
          type="month"
          dir="ltr"
          w={200}
          value={month}
          onChange={(event) => update({ month: event.currentTarget.value })}
        />
        <TextInput label={t("cash:advances.search")} w={260} value={search} onChange={(event) => update({ q: event.currentTarget.value })} />
      </Group>
      <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
        {t("cash:advances.help")}
      </Alert>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {response && response.items.length === 0 ? <GenericEmptyComponent message={t("cash:advances.empty")} /> : null}

      {response && response.items.length > 0 ? (
        <Table.ScrollContainer minWidth={600}>
          <Table verticalSpacing="sm" aria-label={t("cash:advances.title")}>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("cash:advances.person")}</Table.Th>
                <Table.Th>{t("cash:advances.site")}</Table.Th>
                <Table.Th>{t("cash:advances.total")}</Table.Th>
                <Table.Th>{t("cash:advances.rejected")}</Table.Th>
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {response.items.map((person) => (
                <Table.Tr key={person.tierId}>
                  <Table.Td fw={700}>
                    <bdi>{person.fullName}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <Stack gap={2}>
                      {person.sites.map((site) => (
                        <Text size="sm" key={site.siteId}>
                          <Ltr>{site.siteCode}</Ltr> · <Ltr>{formatAmount(site.total)}</Ltr>
                        </Text>
                      ))}
                    </Stack>
                  </Table.Td>
                  <Table.Td fw={700}>
                    <Ltr>{formatAmount(person.total)}</Ltr>
                  </Table.Td>
                  <Table.Td>{person.rejectedTotal > 0 ? <Ltr>{formatAmount(person.rejectedTotal)}</Ltr> : "—"}</Table.Td>
                </Table.Tr>
              ))}
            </Table.Tbody>
            <Table.Tfoot>
              <Table.Tr>
                <Table.Th colSpan={2}>{t("cash:advances.totalAll")}</Table.Th>
                <Table.Th>
                  <Ltr>{formatAmount(response.total)}</Ltr>
                </Table.Th>
                <Table.Th>{response.rejectedTotal > 0 ? <Ltr>{formatAmount(response.rejectedTotal)}</Ltr> : "—"}</Table.Th>
              </Table.Tr>
            </Table.Tfoot>
          </Table>
        </Table.ScrollContainer>
      ) : null}
    </Stack>
  );
};
