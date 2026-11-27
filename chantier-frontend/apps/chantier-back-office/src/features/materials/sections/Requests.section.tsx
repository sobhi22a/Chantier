import { useParams } from "react-router-dom";
import { useTranslation } from "react-i18next";

import { RequestsBrowserContainer } from "../containers/RequestsBrowser.container";

/** Page « Demandes de matériaux » (route `/materials/requests`) ; `:siteId/:requestId` ouvre le tiroir de détail. */
const RequestsSection = () => {
  const { t } = useTranslation("materials");
  const { siteId, requestId } = useParams<{ siteId: string; requestId: string }>();

  return (
    <>
      <title>{t("list.title")}</title>
      <RequestsBrowserContainer open={siteId && requestId ? { siteId, requestId } : undefined} />
    </>
  );
};

export default RequestsSection;
