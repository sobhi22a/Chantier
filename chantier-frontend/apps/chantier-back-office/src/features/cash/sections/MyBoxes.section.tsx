import { Stack, Title } from "@mantine/core";
import { useTranslation } from "react-i18next";
import { useParams } from "react-router-dom";

import { MyBoxesContainer } from "../containers/MyBoxes.container";

/** Mes caisses (route `/cash/mine`) ; `/cash/mine/:boxId/expenses/:expenseId` ouvre la dépense dans un tiroir. */
const MyBoxesSection = () => {
  const { t } = useTranslation("cash");
  const { boxId, expenseId } = useParams<{ boxId: string; expenseId: string }>();

  return (
    <Stack gap="md">
      <title>{t("mine.title")}</title>
      <Title order={1}>{t("mine.title")}</Title>
      <MyBoxesContainer routeBoxId={boxId} openExpenseId={expenseId} />
    </Stack>
  );
};

export default MyBoxesSection;
