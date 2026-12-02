import { Anchor, Group, Stack, Title } from "@mantine/core";
import { IconArrowLeft } from "@tabler/icons-react";
import { useTranslation } from "react-i18next";
import { Link, useLocation, useNavigate, useParams } from "react-router-dom";

import { CASH_OVERVIEW_PERMISSIONS, usePermissions } from "@chantier-frontend/authentication";

import { BACK_OFFICE_ROUTES, cashBoxPath } from "../../../app/providers/router/navigationRoutes";
import { BoxPanelContainer } from "../containers/BoxPanel.container";

/**
 * Fiche d'une caisse (route `/cash/boxes/:boxId`) : chiffres, alimentations à traiter, journal paginé ; `…/expenses/:expenseId`
 * ouvre la dépense dans un tiroir. Lien partageable : une caisse qu'on n'a pas le droit de voir est « introuvable ».
 */
const BoxDetailSection = () => {
  const { t } = useTranslation("cash");
  const { can } = usePermissions();
  const navigate = useNavigate();
  const { search } = useLocation();
  const { boxId, expenseId } = useParams<{ boxId: string; expenseId: string }>();
  const overview = CASH_OVERVIEW_PERMISSIONS.some((permission) => can(permission));

  if (!boxId) return null;

  return (
    <Stack gap="md">
      <title>{t("detail.boxTitle")}</title>
      <Group justify="space-between" align="center" wrap="wrap">
        <Title order={1}>{t("detail.boxTitle")}</Title>
        <Anchor component={Link} to={overview ? BACK_OFFICE_ROUTES.CASH_BOXES : BACK_OFFICE_ROUTES.CASH_MINE}>
          <Group gap={4} component="span">
            <IconArrowLeft size={16} className="rtl-flip" aria-hidden />
            {overview ? t("detail.backToBoxes") : t("detail.backToMine")}
          </Group>
        </Anchor>
      </Group>
      <BoxPanelContainer
        key={boxId}
        boxId={boxId}
        expenseBase={BACK_OFFICE_ROUTES.CASH_BOXES}
        openExpenseId={expenseId}
        onCloseExpense={() => void navigate({ pathname: cashBoxPath(boxId), search })}
      />
    </Stack>
  );
};

export default BoxDetailSection;
