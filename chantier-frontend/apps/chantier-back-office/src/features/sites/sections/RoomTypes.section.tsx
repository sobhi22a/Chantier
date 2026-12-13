import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { RoomTypesBrowserContainer } from "../containers/RoomTypesBrowser.container";

/** Page « Types de local » (route `/room-types`). */
const RoomTypesSection = () => {
  const { t } = useTranslation("sites");

  return (
    <PageShell title={t("roomTypesAdmin.title")}>
      <RoomTypesBrowserContainer />
    </PageShell>
  );
};

export default RoomTypesSection;
