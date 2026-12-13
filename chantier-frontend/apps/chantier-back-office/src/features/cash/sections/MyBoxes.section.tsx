import { useTranslation } from "react-i18next";
import { useParams } from "react-router-dom";

import { PageShell } from "../../../shared/components/PageShell";
import { MyBoxesContainer } from "../containers/MyBoxes.container";

/** Mes caisses (route `/cash/mine`) ; `/cash/mine/:boxId/expenses/:expenseId` ouvre la dépense dans un tiroir. */
const MyBoxesSection = () => {
  const { t } = useTranslation("cash");
  const { boxId, expenseId } = useParams<{ boxId: string; expenseId: string }>();

  return (
    <PageShell title={t("mine.title")}>
      <MyBoxesContainer routeBoxId={boxId} openExpenseId={expenseId} />
    </PageShell>
  );
};

export default MyBoxesSection;
