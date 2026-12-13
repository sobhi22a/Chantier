import { useTranslation } from "react-i18next";
import { useParams } from "react-router-dom";

import { PageShell } from "../../../shared/components/PageShell";
import { FollowUpContainer } from "../containers/FollowUp.container";

/** Page « Suivi des approvisionnements » (route `/materials/follow-up`) ; `:siteId/:requestId` ouvre le tiroir de détail. */
const FollowUpSection = () => {
  const { t } = useTranslation("materials");
  const { siteId, requestId } = useParams<{ siteId: string; requestId: string }>();

  return (
    <PageShell title={t("followUp.title")}>
      <FollowUpContainer open={siteId && requestId ? { siteId, requestId } : undefined} />
    </PageShell>
  );
};

export default FollowUpSection;
