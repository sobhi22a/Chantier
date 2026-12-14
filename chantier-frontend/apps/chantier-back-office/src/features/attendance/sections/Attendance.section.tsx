import { useTranslation } from "react-i18next";

import { PageShell } from "../../../shared/components/PageShell";
import { AttendanceContainer } from "../containers/Attendance.container";

/** Pointage mensuel (route `/team/attendance`). */
const AttendanceSection = () => {
  const { t } = useTranslation("team");

  return (
    <PageShell title={t("attendance.title")}>
      <AttendanceContainer />
    </PageShell>
  );
};

export default AttendanceSection;
