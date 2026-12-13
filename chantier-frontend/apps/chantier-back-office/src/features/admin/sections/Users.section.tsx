import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { UsersBrowserContainer } from "../containers/UsersBrowser.container";

/** Page « Utilisateurs » (route `/admin/users`). */
const UsersSection = () => {
  const { t } = useTranslation("team");

  return (
    <PageShell title={t("users.title")}>
      <UsersBrowserContainer />
    </PageShell>
  );
};

export default UsersSection;
