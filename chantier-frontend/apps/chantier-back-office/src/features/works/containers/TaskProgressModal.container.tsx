import { Button, Group, Modal, NumberInput, Progress, Stack } from "@mantine/core";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { useWorkTasksProgressMutation } from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

const QUICK_VALUES = [25, 50, 75, 100] as const;

export interface TaskProgressModalContainerProps {
  siteId: string;
  task: { id: string; number: string; progress: number };
  onClose: () => void;
}

/** Avancement d'un travail en % ; à 100 %, le serveur le marque terminé à la date du jour. */
export const TaskProgressModalContainer = ({ siteId, task, onClose }: TaskProgressModalContainerProps) => {
  const { t } = useTranslation(["team", "common"]);
  const { showNotification } = useNotifications();
  const [value, setValue] = useState<number | string>(task.progress);
  const [invalid, setInvalid] = useState(false);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [save, { isLoading }] = useWorkTasksProgressMutation();

  const percent = typeof value === "number" && Number.isInteger(value) && value >= 0 && value <= 100 ? value : null;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (percent === null) {
      setInvalid(true);
      return;
    }
    setSubmitError(null);
    try {
      await save({ siteId, taskId: task.id, taskProgressBody: { progress: percent } }).unwrap();
      showNotification({ type: "success", message: t(percent === 100 ? "team:tasks.completed" : "team:tasks.progressSaved") });
      onClose();
    } catch (error) {
      setSubmitError(error);
    }
  };

  return (
    <Modal opened onClose={onClose} title={t("team:tasks.progressTitle", { number: task.number })}>
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts<never> error={submitError} generalTitle={t("team:tasks.generalError")} />
          <NumberInput
            label={t("team:tasks.fields.progress")}
            description={t("team:tasks.fields.progressHelp")}
            required
            min={0}
            max={100}
            step={5}
            allowDecimal={false}
            allowNegative={false}
            clampBehavior="none"
            suffix=" %"
            value={value}
            onChange={(next) => {
              setValue(next);
              setInvalid(false);
            }}
            error={invalid ? t("team:tasks.errors.progress") : undefined}
          />
          <Progress value={percent ?? 0} size="lg" aria-hidden />
          <Group gap="xs">
            {QUICK_VALUES.map((quick) => (
              <Button key={quick} variant={percent === quick ? "filled" : "default"} onClick={() => setValue(quick)}>
                {t("team:tasks.percent", { value: quick })}
              </Button>
            ))}
          </Group>
          <Group justify="flex-end">
            <Button variant="default" onClick={onClose} disabled={isLoading}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isLoading}>
              {t("common:actions.save")}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
