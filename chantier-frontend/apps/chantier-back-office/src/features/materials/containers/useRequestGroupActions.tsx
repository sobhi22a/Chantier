import { ActionIcon, Button, Group, Menu } from "@mantine/core";
import { IconCheck, IconDots, IconX } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useApiErrorMessage,
  useMaterialSettingsGetQuery,
  useRequestsApproveBatchMutation,
  useRequestsRejectMutation,
  type MaterialRequestResponse,
} from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { useNotifications } from "@chantier-frontend/user-interface";

import { ReasonDialog } from "../components/ReasonDialog.component";
import { toReasonBody, type ReasonFormValues } from "../types/reasonForm.zod";
import { groupNumber } from "../types/requestGroups";
import { NOTE_MAX } from "../types/requestForm.zod";

/**
 * Valider ou refuser d'un geste les lignes « Demandée » d'une demande (CA-MAT-003) : chaque ligne reste tracée séparément.
 * Proposé à partir de deux lignes affichées ; sinon le bouton de la ligne suffit. Sans `Requests.Approve` : rien.
 */
export const useRequestGroupActions = () => {
  const { t } = useTranslation("materials");
  const { can } = usePermissions();
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const canApprove = can("Requests.Approve");
  const settings = useMaterialSettingsGetQuery(undefined, { skip: !canApprove });
  const [approveBatch, { isLoading: isApproving }] = useRequestsApproveBatchMutation();
  const [rejectRequest] = useRequestsRejectMutation();
  const [rejecting, setRejecting] = useState<MaterialRequestResponse[] | null>(null);

  const approveAll = async (lines: readonly MaterialRequestResponse[]) => {
    const first = lines[0];
    if (!first) return;
    try {
      const { results } = await approveBatch({ siteId: first.siteId, requestIdsBody: { requestIds: lines.map((line) => line.id) } }).unwrap();
      const refused = results.filter((result) => result.outcome === "rejected");
      if (refused.length === 0) {
        showNotification({ type: "success", message: t("approve.groupDone", { number: groupNumber(first.number), count: results.length }) });
        return;
      }
      for (const result of refused) {
        const number = lines.find((line) => line.id === result.requestId)?.number ?? result.requestId;
        showNotification({ type: "error", message: t("approve.lineRefused", { number, reason: t(`errors:${result.code}`, { defaultValue: result.code ?? "" }) }) });
      }
    } catch (error) {
      showNotification({ type: "error", message: getMessage(error) });
    }
  };

  const rejectAll = async (lines: readonly MaterialRequestResponse[], values: ReasonFormValues): Promise<unknown> => {
    try {
      // Une ligne après l'autre : un refus impossible arrête la suite et s'affiche ; les lignes déjà refusées le restent.
      for (const line of lines) {
        await rejectRequest({ siteId: line.siteId, requestId: line.id, reasonBody: toReasonBody(values) }).unwrap();
      }
      showNotification({ type: "success", message: t("reject.groupDone", { number: groupNumber(lines[0]?.number ?? ""), count: lines.length }) });
      setRejecting(null);
      return undefined;
    } catch (error) {
      showNotification({ type: "error", message: getMessage(error) });
      return error;
    }
  };

  const renderGroupActions = (lines: readonly MaterialRequestResponse[]) => {
    const pending = lines.filter((line) => line.status === "Requested");
    if (!canApprove || pending.length < 2) return null;
    const number = groupNumber(pending[0]?.number ?? "");
    return (
      <Group gap="xs" wrap="nowrap">
        <Button
          size="compact-md"
          variant="light"
          leftSection={<IconCheck size={14} aria-hidden />}
          loading={isApproving}
          aria-label={t("approve.group", { count: pending.length, number })}
          onClick={() => void approveAll(pending)}
        >
          {t("approve.groupShort", { count: pending.length })}
        </Button>
        <Menu position="bottom-end">
          <Menu.Target>
            <ActionIcon variant="default" size="lg" aria-label={t("list.moreGroupActions", { number })}>
              <IconDots size={16} aria-hidden />
            </ActionIcon>
          </Menu.Target>
          <Menu.Dropdown>
            <Menu.Item color="red" leftSection={<IconX size={16} aria-hidden />} onClick={() => setRejecting(pending)}>
              {t("reject.group", { count: pending.length })}
            </Menu.Item>
          </Menu.Dropdown>
        </Menu>
      </Group>
    );
  };

  return {
    renderGroupActions: canApprove ? renderGroupActions : undefined,
    dialog:
      rejecting && settings.data ? (
        <ReasonDialog
          title={t("reject.groupTitle", { number: groupNumber(rejecting[0]?.number ?? ""), count: rejecting.length })}
          intro={t("reject.intro")}
          confirmLabel={t("reject.confirm")}
          reasons={settings.data.reasons.rejection}
          noteMaxLength={settings.data.noteMaxLength ?? NOTE_MAX}
          onCancel={() => setRejecting(null)}
          onSubmit={(values) => rejectAll(rejecting, values)}
        />
      ) : null,
  };
};
