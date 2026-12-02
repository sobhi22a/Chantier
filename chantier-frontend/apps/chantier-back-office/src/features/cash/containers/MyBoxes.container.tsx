import { Button, Checkbox, Group, Paper, Stack, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";
import { useLocation, useNavigate } from "react-router-dom";

import { useApiErrorMessage, useCashBoxesMineQuery } from "@chantier-frontend/api-core";
import { formatAmount, Ltr } from "@chantier-frontend/i18n";
import { GenericEmptyComponent, GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { BACK_OFFICE_ROUTES } from "../../../app/providers/router/navigationRoutes";
import { useUrlFilters } from "../../../shared/hooks/useUrlFilters";
import { BoxPanelContainer } from "./BoxPanel.container";

export interface MyBoxesContainerProps {
  /** Caisse de l'adresse `/cash/mine/:boxId/expenses/:expenseId` (tiroir ouvert) : elle est aussi la caisse choisie. */
  routeBoxId?: string;
  openExpenseId?: string;
}

/**
 * « Mes caisses » (CA-CAI-007.1, 007.9) : une pastille par caisse (code du chantier et solde), « Total de mes caisses » à partir de
 * deux caisses, puis la caisse choisie. Le total est une information : on ne dépense jamais « sur le total », chaque dépense se
 * saisit sur la caisse du chantier qui en profite. La caisse choisie est dans l'URL (`?box=`), comme les filtres du journal.
 */
export const MyBoxesContainer = ({ routeBoxId, openExpenseId }: MyBoxesContainerProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { describe } = useApiErrorMessage();
  const navigate = useNavigate();
  const { search } = useLocation();
  const { params, update } = useUrlFilters();
  const includeClosed = params.get("closed") === "1";
  const { data, isLoading, isError, error, refetch } = useCashBoxesMineQuery({ includeClosed: includeClosed || undefined });

  if (isLoading) return <GenericLoaderComponent />;
  if (isError || !data) return <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} />;

  const requested = routeBoxId ?? params.get("box");
  const selected = data.items.find((box) => box.id === requested) ?? data.items[0];
  const closeExpense = () => void navigate({ pathname: BACK_OFFICE_ROUTES.CASH_MINE, search });

  return (
    <Stack gap="lg">
      <Group justify="space-between" align="flex-end" wrap="wrap">
        <Checkbox label={t("cash:mine.includeClosed")} checked={includeClosed} onChange={(event) => update({ closed: event.currentTarget.checked ? "1" : null })} />
      </Group>

      {data.items.length === 0 ? (
        <GenericEmptyComponent message={t("cash:mine.empty")} />
      ) : (
        <>
          <Paper withBorder radius="lg" p="md" component="section" aria-label={t("cash:mine.pills")}>
            <Stack gap="sm">
              <Group gap="sm" role="group" aria-label={t("cash:mine.pills")}>
                {data.items.map((box) => (
                  <Button
                    key={box.id}
                    size="md"
                    variant={box.id === selected?.id ? "filled" : "default"}
                    aria-pressed={box.id === selected?.id}
                    // Changer de caisse repart d'un journal sans filtre : les filtres ne valent que pour la caisse qui les a posés.
                    onClick={() => update({ box: box.id, category: null, status: null, month: null, from: null, to: null, noProof: null })}
                  >
                    <Ltr>{box.siteCode}</Ltr>
                    {" · "}
                    <Ltr>{formatAmount(box.balance)}</Ltr>
                  </Button>
                ))}
              </Group>
              {data.items.length > 1 ? (
                <Text size="sm" c="dimmed">
                  {t("cash:mine.total")} <Ltr>{formatAmount(data.totalBalance)}</Ltr>
                </Text>
              ) : null}
            </Stack>
          </Paper>
          {selected ? (
            <BoxPanelContainer
              key={selected.id}
              boxId={selected.id}
              expenseBase={BACK_OFFICE_ROUTES.CASH_MINE}
              openExpenseId={routeBoxId === selected.id ? openExpenseId : undefined}
              onCloseExpense={closeExpense}
            />
          ) : null}
        </>
      )}
    </Stack>
  );
};
