import { Badge, Button, Group, Progress, Table, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";

import type { WorkTaskResponse, WorkTaskStatus } from "@chantier-frontend/api-core";
import { formatDateOnly, Ltr, pickLocalizedName, QuantityText, useLanguage, ZoneLabel } from "@chantier-frontend/i18n";

export type TaskAction = "start" | "progress" | "complete" | "accept" | "edit" | "cancel" | "remove" | "stop";

const STATUS_COLOR: Record<WorkTaskStatus, string> = {
  Planned: "gray",
  InProgress: "blue",
  Done: "green",
  Accepted: "teal",
  Cancelled: "red",
};

export interface TaskRights {
  update: boolean;
  approve: boolean;
}

const DESTRUCTIVE_ACTIONS: ReadonlySet<TaskAction> = new Set(["cancel", "remove", "stop"]);

/** Travail pas encore terminé : on peut saisir son avancement ou le terminer. */
export const isOpenTask = (status: WorkTaskStatus): boolean => status === "Planned" || status === "InProgress";

/** Actions possibles : elles suivent le statut et les droits ; le serveur reste juge. Une tâche payée ne change plus. */
export const taskActions = (status: WorkTaskStatus, rights: TaskRights, inPayslip = false): TaskAction[] => {
  const actions: TaskAction[] = [];
  if (rights.update && status === "Planned") actions.push("start");
  if (rights.update && isOpenTask(status)) actions.push("progress", "complete");
  if (rights.approve && status === "Done") actions.push("accept");
  if (inPayslip) return actions;
  // Pas commencée : on retire l'ouvrier ; en cours : on arrête la tâche ; terminée : on l'annule.
  if (rights.update && status !== "Accepted" && status !== "Cancelled") {
    actions.push("edit", status === "Planned" ? "remove" : status === "InProgress" ? "stop" : "cancel");
  }
  if (rights.approve && status === "Accepted") actions.push("cancel");
  return actions;
};

export interface TasksTableProps {
  tasks: readonly WorkTaskResponse[];
  rights: TaskRights;
  onAction: (action: TaskAction, task: WorkTaskResponse) => void;
}

/** Tâches : numéro, zone, ouvrier, métier, quantité, date, statut. */
export const TasksTable = ({ tasks, rights, onAction }: TasksTableProps) => {
  const { t } = useTranslation(["team", "common"]);
  const { language } = useLanguage();
  const hasActions = rights.update || rights.approve;

  return (
    <Table.ScrollContainer minWidth={960}>
      <Table>
        <Table.Thead>
          <Table.Tr>
            <Table.Th>{t("team:tasks.columns.number")}</Table.Th>
            <Table.Th>{t("team:tasks.columns.zone")}</Table.Th>
            <Table.Th>{t("team:tasks.columns.worker")}</Table.Th>
            <Table.Th>{t("team:tasks.columns.trade")}</Table.Th>
            <Table.Th>{t("team:tasks.columns.quantity")}</Table.Th>
            <Table.Th>{t("team:tasks.columns.date")}</Table.Th>
            <Table.Th>{t("team:tasks.columns.state")}</Table.Th>
            {hasActions ? <Table.Th>{t("team:tasks.columns.actions")}</Table.Th> : null}
          </Table.Tr>
        </Table.Thead>
        <Table.Tbody>
          {tasks.map((task) => (
            <Table.Tr key={task.id}>
              <Table.Td fw={700}>
                <Ltr>{task.number}</Ltr>
              </Table.Td>
              <Table.Td>
                <ZoneLabel zone={task.zone} />
              </Table.Td>
              <Table.Td>
                <bdi>{task.workerName}</bdi>
              </Table.Td>
              <Table.Td>
                <bdi>{pickLocalizedName({ name: task.tradeNameFr, nameAr: task.tradeNameAr }, language)}</bdi>
              </Table.Td>
              <Table.Td>
                <QuantityText quantity={task.quantity} />
              </Table.Td>
              <Table.Td>
                <Text size="sm">
                  {task.completedOn
                    ? t("team:tasks.doneOn", { date: formatDateOnly(task.completedOn) })
                    : t("team:tasks.plannedOn", { date: formatDateOnly(task.plannedDate) })}
                </Text>
              </Table.Td>
              <Table.Td>
                <Badge color={STATUS_COLOR[task.status]} variant="light" size="lg">
                  {t(`team:tasks.status.${task.status}`)}
                </Badge>
                {task.status === "InProgress" ? (
                  <>
                    <Text size="sm">{t("team:tasks.percent", { value: task.progress })}</Text>
                    <Progress value={task.progress} size="sm" w={100} aria-hidden />
                  </>
                ) : null}
                {task.paidPercent > 0 ? (
                  <Badge color={task.paidPercent === 100 ? "green" : "orange"} tt="none" display="block" mt={4}>
                    {task.paidPercent === 100 ? t("team:tasks.paid") : t("team:tasks.paidPartial", { value: task.paidPercent })}
                  </Badge>
                ) : null}
                {task.inPayslip && task.paidPercent === 0 ? (
                  <Text size="xs" c="dimmed">
                    {t("team:tasks.inPayslip")}
                  </Text>
                ) : null}
                {task.cancelReason ? (
                  <Text size="xs" c="dimmed">
                    <bdi>{task.cancelReason}</bdi>
                  </Text>
                ) : null}
              </Table.Td>
              {hasActions ? (
                <Table.Td>
                  <Group gap="xs">
                    {taskActions(task.status, rights, task.inPayslip).map((action) => {
                      const label = action === "edit" ? t("common:actions.edit") : t(`team:tasks.actions.${action}`);
                      return (
                        <Button
                          key={action}
                          variant={DESTRUCTIVE_ACTIONS.has(action) ? "subtle" : "default"}
                          color={DESTRUCTIVE_ACTIONS.has(action) ? "red" : undefined}
                          size="compact-md"
                          aria-label={t("team:tasks.actionLabel", { action: label, number: task.number })}
                          onClick={() => onAction(action, task)}
                        >
                          {label}
                        </Button>
                      );
                    })}
                  </Group>
                </Table.Td>
              ) : null}
            </Table.Tr>
          ))}
        </Table.Tbody>
      </Table>
    </Table.ScrollContainer>
  );
};
