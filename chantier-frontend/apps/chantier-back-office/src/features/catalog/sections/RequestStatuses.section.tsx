import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { RequestStatusesBrowserContainer } from "../containers/RequestStatusesBrowser.container";

/** Page « Statuts des demandes » (route `/catalog/request-statuses`), administration. */
const RequestStatusesSection = () => {
  const { t } = useTranslation("materials");

  return (
    <PageShell title={t("statusAdmin.title")}>
      <RequestStatusesBrowserContainer />
    </PageShell>
  );
};

export default RequestStatusesSection;
