import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { RolesBrowserContainer } from "../containers/RolesBrowser.container";

/** Page « Rôles et droits » (route `/admin/roles`). */
const RolesSection = () => {
  const { t } = useTranslation("team");

  return (
    <PageShell title={t("roles.title")}>
      <RolesBrowserContainer />
    </PageShell>
  );
};

export default RolesSection;
