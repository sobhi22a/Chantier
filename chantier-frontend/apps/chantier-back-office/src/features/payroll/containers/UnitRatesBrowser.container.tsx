import { Button, Group, Stack, Table } from "@mantine/core";
import { IconPlus } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useUnitRatesDeleteMutation, useUnitRatesListQuery, type MeasureUnit, type UnitRateResponse } from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { formatAmount, Ltr, MEASURE_UNITS, useQuantityFormatter, useSelectableUnits } from "@chantier-frontend/i18n";
import {
  GenericConfirmDialogComponent,
  GenericEmptyComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { UnitRateFormModalContainer } from "./UnitRateFormModal.container";

/** Unités et prix par défaut : au plus un prix par unité, repris dans la paie. */
export const UnitRatesBrowserContainer = () => {
  const { t } = useTranslation(["team", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { unitName } = useQuantityFormatter();
  const selectable = useSelectableUnits();
  const { showNotification } = useNotifications();
  const [editing, setEditing] = useState<UnitRateResponse | "new" | null>(null);
  const [deleting, setDeleting] = useState<UnitRateResponse | null>(null);
  const [remove, removeState] = useUnitRatesDeleteMutation();
  const { data, isLoading, isError, error, refetch } = useUnitRatesListQuery();
  const canUpdate = can(PERMISSIONS_RESOURCES.PAYROLL, "Update");
  const freeUnits: MeasureUnit[] = selectable(MEASURE_UNITS).filter((unit) => !data?.items.some((rate) => rate.unit === unit));

  const confirmDelete = async () => {
    if (!deleting) return;
    try {
      await remove({ unitRateId: deleting.id }).unwrap();
      showNotification({ type: "success", message: t("team:unitRates.deleted") });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setDeleting(null);
    }
  };

  return (
    <Stack gap="md">
      {canUpdate && data && freeUnits.length > 0 ? (
        <Group justify="flex-end">
          <Button leftSection={<IconPlus size={18} aria-hidden />} onClick={() => setEditing("new")}>
            {t("team:unitRates.create")}
          </Button>
        </Group>
      ) : null}

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}
      {data && data.items.length === 0 ? <GenericEmptyComponent message={t("team:unitRates.empty")} /> : null}

      {data && data.items.length > 0 ? (
        <Table.ScrollContainer minWidth={480}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("team:unitRates.unit")}</Table.Th>
                <Table.Th>{t("team:unitRates.priceColumn")}</Table.Th>
                {canUpdate ? <Table.Th>{t("team:payroll.columns.actions")}</Table.Th> : null}
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {data.items.map((rate) => (
                <Table.Tr key={rate.id}>
                  <Table.Td fw={700}>{unitName(rate.unit)}</Table.Td>
                  <Table.Td>
                    <Ltr>{formatAmount(rate.unitPrice)}</Ltr>
                  </Table.Td>
                  {canUpdate ? (
                    <Table.Td>
                      <Group gap="xs" wrap="nowrap">
                        <Button
                          variant="default"
                          size="compact-md"
                          aria-label={t("team:unitRates.edit", { unit: unitName(rate.unit) })}
                          onClick={() => setEditing(rate)}
                        >
                          {t("common:actions.edit")}
                        </Button>
                        <Button
                          variant="subtle"
                          color="red"
                          size="compact-md"
                          aria-label={t("team:unitRates.delete", { unit: unitName(rate.unit) })}
                          onClick={() => setDeleting(rate)}
                        >
                          {t("team:payroll.actions.delete")}
                        </Button>
                      </Group>
                    </Table.Td>
                  ) : null}
                </Table.Tr>
              ))}
            </Table.Tbody>
          </Table>
        </Table.ScrollContainer>
      ) : null}

      {editing ? (
        <UnitRateFormModalContainer rate={editing === "new" ? undefined : editing} freeUnits={freeUnits} onClose={() => setEditing(null)} />
      ) : null}

      <GenericConfirmDialogComponent
        opened={deleting !== null}
        danger
        title={t("team:unitRates.deleteTitle")}
        message={t("team:unitRates.deleteMessage", { unit: deleting ? unitName(deleting.unit) : "" })}
        confirmLabel={t("team:payroll.actions.delete")}
        loading={removeState.isLoading}
        onCancel={() => setDeleting(null)}
        onConfirm={() => void confirmDelete()}
      />
    </Stack>
  );
};
