import { Button, Group, Modal, Stack } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useWorkTasksCompleteMutation } from "@chantier-frontend/api-core";
import { todayDateOnly } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

export interface TaskCompleteModalContainerProps {
  siteId: string;
  task: { id: string; number: string };
  onClose: () => void;
}

/** Marquer un travail terminé, avec sa date de fin. */
export const TaskCompleteModalContainer = ({ siteId, task, onClose }: TaskCompleteModalContainerProps) => {
  const { t } = useTranslation(["team", "common"]);
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [completedOn, setCompletedOn] = useState(todayDateOnly());
  const [complete, { isLoading }] = useWorkTasksCompleteMutation();

  const confirm = async () => {
    try {
      await complete({ siteId, taskId: task.id, completeTaskBody: { completedOn } }).unwrap();
      showNotification({ type: "success", message: t("team:tasks.completed") });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    } finally {
      onClose();
    }
  };

  return (
    <Modal opened onClose={onClose} title={t("team:tasks.completeTitle", { number: task.number })}>
      <Stack gap="md">
        <DatePickerInput
          label={t("team:tasks.fields.completedOn")}
          required
          maxDate={todayDateOnly()}
          valueFormat="DD/MM/YYYY"
          value={completedOn}
          onChange={(value) => setCompletedOn(value ?? todayDateOnly())}
        />
        <Group justify="flex-end">
          <Button variant="default" onClick={onClose}>
            {t("common:actions.cancel")}
          </Button>
          <Button loading={isLoading} onClick={() => void confirm()}>
            {t("team:tasks.actions.complete")}
          </Button>
        </Group>
      </Stack>
    </Modal>
  );
};
