import { ActionIcon, Button, Group, Modal, SegmentedControl, Select, Stack, Text, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { IconPlus, IconTrash } from "@tabler/icons-react";
import { useRef, useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  usePayrollGetSettingsQuery,
  usePayrollSetSettingsMutation,
  usePayrollTasksQuery,
  useTradesListQuery,
  type MeasureUnit,
  type PayrollTaskResponse,
  type PayrollTasksResponse,
  type TierPayResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { pickLocalizedName, todayDateOnly, useLanguage, useQuantityFormatter, useSelectableUnits } from "@chantier-frontend/i18n";
import { GenericErrorComponent, GenericLoaderComponent, useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { WORK_UNITS } from "../../works/types/taskForm";
import { TaskPayments } from "../components/TaskPayments.component";
import {
  amountText,
  availablePercent,
  parsePercent,
  settingsToForm,
  tasksToChoices,
  toSettingsRequest,
  toTaskPayments,
  validateTaskChoices,
  validateTierPay,
  type RateRow,
  type TaskChoice,
  type TaskChoiceErrors,
  type TierPayErrors,
  type TierPayFormValues,
} from "../types/payrollForm";

const firstOfMonth = () => `${todayDateOnly().slice(0, 7)}-01`;

interface TierPayFormProps {
  settings: TierPayResponse;
  tasks: PayrollTasksResponse;
  monthlySlip: boolean;
  /** Un utilisateur de l'application se paie au mois seulement. */
  monthlyOnly: boolean;
  onReload: () => void;
  onClose: () => void;
}

const TierPayForm = ({ settings, tasks, monthlySlip, monthlyOnly, onReload, onClose }: TierPayFormProps) => {
  const { t } = useTranslation(["team", "common"]);
  const { language } = useLanguage();
  const { unitName } = useQuantityFormatter();
  const selectable = useSelectableUnits();
  const { showNotification } = useNotifications();
  const { can } = usePermissions();
  const [values, setValues] = useState<TierPayFormValues>(() => settingsToForm(settings, firstOfMonth()));
  const [choices, setChoices] = useState(() => tasksToChoices(tasks.items));
  const [taskErrors, setTaskErrors] = useState<TaskChoiceErrors>({});
  const [errors, setErrors] = useState<TierPayErrors>({});
  const [submitError, setSubmitError] = useState<unknown>(null);
  const added = useRef(0);
  const [save, { isLoading }] = usePayrollSetSettingsMutation();
  const { data: trades } = useTradesListQuery({ includeInactive: true });

  const tradeOptions = (trades?.items ?? []).map((trade) => ({
    value: trade.id,
    label: pickLocalizedName({ name: trade.nameFr, nameAr: trade.nameAr }, language),
  }));
  const message = (key: string | undefined) => (key ? t(key as "team:payroll.errors.price") : undefined);

  const change = (changes: Partial<TierPayFormValues>) => {
    setValues((previous) => ({ ...previous, ...changes }));
    setErrors({});
  };
  const changeRate = (key: string, changes: Partial<RateRow>) =>
    change({ rates: values.rates.map((rate) => (rate.key === key ? { ...rate, ...changes } : rate)) });

  const changeTask = (task: PayrollTaskResponse, changes: Partial<TaskChoice>) => {
    setTaskErrors({});
    setChoices((previous) => {
      const next = { ...previous[task.taskId], ...changes };
      // Un avancement saisi propose la part correspondante.
      if (changes.progress !== undefined) {
        const progress = parsePercent(changes.progress);
        if (progress !== null) next.percent = String(availablePercent(progress, task.otherPercent));
      }
      // Jamais payée : le prix saisi plus haut pour ce métier passe avant le prix par défaut proposé.
      const untouched = task.onPayslip === null && task.history.length === 0 && next.price === amountText(task.suggestedUnitPrice);
      if (changes.selected && (next.price === "" || untouched)) {
        const own = values.rates.find((rate) => rate.tradeId === task.tradeId && rate.unit === task.quantity.unit)?.price;
        next.price = own || next.price;
      }
      return { ...previous, [task.taskId]: next };
    });
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isLoading) return;
    const found = validateTierPay(values);
    setErrors(found);
    const perTask = values.mode === "PerTask" && !tasks.slipIsPaid && !monthlySlip;
    const foundTasks = perTask ? validateTaskChoices(tasks.items, choices) : {};
    setTaskErrors(foundTasks);
    if (Object.keys(found).length > 0 || Object.keys(foundTasks).length > 0) return;
    setSubmitError(null);
    const chosen = toTaskPayments(tasks.items, choices);
    // La fiche n'est touchée que si la sélection a changé.
    const changed = JSON.stringify(chosen) !== JSON.stringify(toTaskPayments(tasks.items, tasksToChoices(tasks.items)));
    try {
      await save({
        tierId: settings.tierId,
        setTierPayRequest: {
          ...toSettingsRequest(values, settings.version),
          payment: perTask && changed ? { month: tasks.month, slipVersion: tasks.slipVersion, tasks: chosen } : null,
        },
      }).unwrap();
      showNotification({ type: "success", message: t("team:payroll.settings.saved") });
      onClose();
    } catch (error) {
      setSubmitError(error);
    }
  };

  return (
    <form onSubmit={(event) => void submit(event)} noValidate>
      <Stack gap="md">
        <FormSubmitAlerts<TierPayResponse>
          error={submitError}
          generalTitle={t("team:payroll.generalError")}
          conflict={{
            title: t("team:payroll.conflictTitle"),
            message: () => t("team:payroll.conflictMessage"),
            reloadLabel: t("common:actions.reload"),
            onReload,
          }}
        />
        {monthlyOnly ? null : (
          <SegmentedControl
            fullWidth
            aria-label={t("team:payroll.settings.mode")}
            data={[
              { value: "Monthly", label: t("team:payroll.mode.Monthly") },
              { value: "PerTask", label: t("team:payroll.mode.PerTask") },
            ]}
            value={values.mode}
            onChange={(mode) => change({ mode: mode === "PerTask" ? "PerTask" : "Monthly" })}
          />
        )}
        {values.mode === "Monthly" ? (
          <TextInput
            label={t("team:payroll.settings.salary")}
            required
            inputMode="decimal"
            dir="ltr"
            value={values.monthlySalary}
            onChange={(event) => change({ monthlySalary: event.currentTarget.value })}
            error={message(errors.monthlySalary)}
          />
        ) : (
          <>
            <DatePickerInput
              label={t("team:payroll.settings.from")}
              description={t("team:payroll.settings.fromHelp")}
              required
              valueFormat="DD/MM/YYYY"
              value={values.taskPayFrom || null}
              onChange={(value) => change({ taskPayFrom: value ?? "" })}
              error={message(errors.taskPayFrom)}
            />
            <Text size="sm">{t("team:payroll.settings.ratesHelp")}</Text>
            {values.rates.map((rate, index) => (
              <Group key={rate.key} align="flex-start" wrap="wrap" gap="xs">
                <Select
                  label={t("team:payroll.settings.trade", { line: index + 1 })}
                  searchable
                  allowDeselect={false}
                  data={tradeOptions}
                  value={rate.tradeId || null}
                  onChange={(value) => changeRate(rate.key, { tradeId: value ?? "" })}
                />
                <Select
                  label={t("team:payroll.settings.unit", { line: index + 1 })}
                  allowDeselect={false}
                  w={150}
                  data={selectable([...new Set([...WORK_UNITS, rate.unit])], [rate.unit]).map((unit) => ({ value: unit, label: unitName(unit) }))}
                  value={rate.unit}
                  onChange={(value) => changeRate(rate.key, { unit: (value ?? "m2") as MeasureUnit })}
                />
                <TextInput
                  label={t("team:payroll.settings.price", { line: index + 1 })}
                  inputMode="decimal"
                  dir="ltr"
                  w={150}
                  value={rate.price}
                  onChange={(event) => changeRate(rate.key, { price: event.currentTarget.value })}
                  error={message(errors.prices?.[rate.key])}
                />
                <ActionIcon
                  variant="subtle"
                  color="red"
                  mt={28}
                  aria-label={t("team:payroll.settings.removeRate", { line: index + 1 })}
                  onClick={() => change({ rates: values.rates.filter((candidate) => candidate.key !== rate.key) })}
                >
                  <IconTrash size={18} aria-hidden />
                </ActionIcon>
              </Group>
            ))}
            {errors.rates ? (
              <Text size="sm" c="red" role="alert">
                {message(errors.rates)}
              </Text>
            ) : null}
            <Group>
              <Button
                variant="default"
                leftSection={<IconPlus size={18} aria-hidden />}
                onClick={() => {
                  added.current += 1;
                  change({ rates: [...values.rates, { key: `new-${added.current}`, tradeId: "", unit: "m2", price: "" }] });
                }}
              >
                {t("team:payroll.settings.addRate")}
              </Button>
            </Group>
          </>
        )}
        {values.mode === "PerTask" ? (
          <TaskPayments
            data={tasks}
            monthlySlip={monthlySlip}
            choices={choices}
            errors={taskErrors}
            canSetProgress={can(PERMISSIONS_RESOURCES.TASKS, "Update")}
            onChange={changeTask}
          />
        ) : null}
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
  );
};

export interface TierPayModalContainerProps {
  tierId: string;
  name: string;
  /** Mois de la fiche sur laquelle vont les tâches choisies (`AAAA-MM`). */
  month: string;
  monthlySlip: boolean;
  monthlyOnly: boolean;
  onClose: () => void;
}

/** Façon de payer un ouvrier : salaire au mois, ou à la tâche avec le choix des travaux à payer ce mois. */
export const TierPayModalContainer = ({ tierId, name, month, monthlySlip, monthlyOnly, onClose }: TierPayModalContainerProps) => {
  const { t } = useTranslation("team");
  const { describe } = useApiErrorMessage();
  const settings = usePayrollGetSettingsQuery({ tierId }, { refetchOnMountOrArgChange: true });
  const tasks = usePayrollTasksQuery({ tierId, month }, { refetchOnMountOrArgChange: true });
  const failed = settings.error ?? tasks.error;
  const isFetching = settings.isFetching || tasks.isFetching;
  const reload = () => {
    void settings.refetch();
    void tasks.refetch();
  };

  return (
    <Modal opened size="xl" onClose={onClose} title={t("payroll.settings.title", { name })}>
      {failed ? <GenericErrorComponent {...describe(failed)} onRetry={reload} /> : null}
      {/* Le formulaire part de valeurs relues, pas du cache. */}
      {!isFetching && settings.data?.tierId === tierId && tasks.data?.tierId === tierId && tasks.data.month === month ? (
        <TierPayForm
          settings={settings.data}
          tasks={tasks.data}
          monthlySlip={monthlySlip}
          monthlyOnly={monthlyOnly}
          onReload={reload}
          onClose={onClose}
        />
      ) : null}
      {isFetching ? <GenericLoaderComponent /> : null}
    </Modal>
  );
};
