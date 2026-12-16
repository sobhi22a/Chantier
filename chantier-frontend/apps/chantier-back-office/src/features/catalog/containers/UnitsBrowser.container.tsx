import { Button, Group, Stack, Table, Text } from "@mantine/core";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useUnitsActivateMutation,
  useUnitsDeactivateMutation,
  useUnitsListQuery,
  type UnitResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { Ltr } from "@chantier-frontend/i18n";
import {
  GenericConfirmDialogComponent,
  GenericErrorComponent,
  GenericLoaderComponent,
  useNotifications,
} from "@chantier-frontend/user-interface";

import { ActiveStateBadge } from "../components/ActiveStateBadge.component";
import { UnitFormModalContainer } from "./UnitFormModal.container";

/** Unités de mesure : liste fixe (désactivées comprises) ; libellés et état modifiables, ni ajout ni suppression (ADR 0028). */
export const UnitsBrowserContainer = () => {
  const { t } = useTranslation(["catalog", "common"]);
  const { can } = usePermissions();
  const { describe, getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [editing, setEditing] = useState<UnitResponse | null>(null);
  const [toggling, setToggling] = useState<UnitResponse | null>(null);
  const [activate, activateState] = useUnitsActivateMutation();
  const [deactivate, deactivateState] = useUnitsDeactivateMutation();
  const { data, isLoading, isError, error, refetch } = useUnitsListQuery({ includeInactive: true });
  const canUpdate = can(PERMISSIONS_RESOURCES.UNITS, "Update");
  const deactivating = toggling?.isActive === true;

  const confirm = async () => {
    if (!toggling) return;
    const unitId = toggling.id;
    try {
      await (toggling.isActive ? deactivate({ unitId }) : activate({ unitId })).unwrap();
      showNotification({ type: "success", message: t(deactivating ? "catalog:units.deactivated" : "catalog:units.activated") });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      setToggling(null);
    }
  };

  return (
    <Stack gap="md">
      <Text c="dimmed">{t("catalog:units.help")}</Text>

      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}

      {data ? (
        <Table.ScrollContainer minWidth={640}>
          <Table>
            <Table.Thead>
              <Table.Tr>
                <Table.Th>{t("catalog:units.columns.code")}</Table.Th>
                <Table.Th>{t("catalog:units.columns.nameFr")}</Table.Th>
                <Table.Th>{t("catalog:units.columns.symbolFr")}</Table.Th>
                <Table.Th>{t("catalog:units.columns.nameAr")}</Table.Th>
                <Table.Th>{t("catalog:units.columns.symbolAr")}</Table.Th>
                <Table.Th>{t("catalog:units.columns.state")}</Table.Th>
                {canUpdate ? <Table.Th>{t("catalog:units.columns.actions")}</Table.Th> : null}
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {data.items.map((unit) => (
                <Table.Tr key={unit.id}>
                  <Table.Td c="dimmed">
                    <Ltr>{unit.code}</Ltr>
                  </Table.Td>
                  <Table.Td fw={700}>
                    <bdi>{unit.nameFr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <bdi>{unit.symbolFr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <bdi>{unit.nameAr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <bdi>{unit.symbolAr}</bdi>
                  </Table.Td>
                  <Table.Td>
                    <ActiveStateBadge isActive={unit.isActive} />
                  </Table.Td>
                  {canUpdate ? (
                    <Table.Td>
                      <Group gap="xs" wrap="nowrap">
                        <Button
                          variant="default"
                          size="compact-md"
                          aria-label={t("catalog:units.edit", { name: unit.nameFr })}
                          onClick={() => setEditing(unit)}
                        >
                          {t("common:actions.edit")}
                        </Button>
                        <Button
                          variant="default"
                          size="compact-md"
                          aria-label={t(unit.isActive ? "catalog:units.deactivate" : "catalog:units.activate", { name: unit.nameFr })}
                          onClick={() => setToggling(unit)}
                        >
                          {t(unit.isActive ? "common:actions.deactivate" : "common:actions.activate")}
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

      {editing ? <UnitFormModalContainer unit={editing} onClose={() => setEditing(null)} /> : null}

      <GenericConfirmDialogComponent
        opened={toggling !== null}
        title={t(deactivating ? "catalog:units.deactivateTitle" : "catalog:units.activateTitle")}
        message={t(deactivating ? "catalog:units.deactivateMessage" : "catalog:units.activateMessage", { name: toggling?.nameFr ?? "" })}
        confirmLabel={t(deactivating ? "common:actions.deactivate" : "common:actions.activate")}
        danger={deactivating}
        loading={activateState.isLoading || deactivateState.isLoading}
        onConfirm={() => void confirm()}
        onCancel={() => setToggling(null)}
      />
    </Stack>
  );
};
