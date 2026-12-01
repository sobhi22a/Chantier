import { Center, Loader, Modal } from "@mantine/core";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import {
  useMaterialSettingsGetQuery,
  useRequestGroupsCreateMutation,
  useRequestsCreateMutation,
  useRequestsUpdateMutation,
  useSitesListQuery,
} from "@chantier-frontend/api-core";
import { todayDateOnly } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { useProductDisplay } from "../components/RequestDetailView.component";
import { RequestForm } from "../components/RequestForm.component";
import { addDays } from "../types/quantityMirror";
import {
  emptyRequestFormValues,
  NOTE_MAX,
  requestToFormValues,
  toCreateRequestGroupRequest,
  toCreateRequestRequest,
  toUpdateRequestRequest,
  type RequestFormValues,
} from "../types/requestForm.zod";
import { draftLine } from "../types/requestTemplates";
import { asRequestDetail, type RequestDetail } from "../types/requestTypes";
import { RequestTemplatesContainer } from "./RequestTemplates.container";

export interface RequestFormModalContainerProps {
  /** Demande à modifier ; absente pour une création. */
  request?: RequestDetail;
  /** Chantier proposé à la création (filtre courant de la liste). */
  defaultSiteId?: string;
  /** Demande à dupliquer : ses produits, quantités, zone et urgence ; la date de besoin repart à la valeur proposée. */
  copyOf?: RequestDetail;
  onClose: () => void;
  onSaved?: (request: RequestDetail) => void;
}

const DEFAULT_NEEDED_BY_DAYS = 3;
const SITES_PAGE_SIZE = 200;

/** Création (numéro `DEM-nnn` donné par le serveur) et modification avec `version` ; avertit d'un doublon possible, sans bloquer. */
export const RequestFormModalContainer = ({ request, defaultSiteId, copyOf, onClose, onSaved }: RequestFormModalContainerProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const { showNotification } = useNotifications();
  const productDisplay = useProductDisplay();
  const [edited, setEdited] = useState<RequestDetail | undefined>(request);
  const [createRequest] = useRequestsCreateMutation();
  const [updateRequest] = useRequestsUpdateMutation();
  const [createGroup] = useRequestGroupsCreateMutation();

  const isCreation = request === undefined;
  const settings = useMaterialSettingsGetQuery();
  const sites = useSitesListQuery({ pageSize: SITES_PAGE_SIZE }, { skip: !isCreation });
  // Les valeurs par défaut viennent du serveur (réglages) : on attend la réponse pour que `defaultValues` ne soit pas figé trop tôt.
  const ready = !settings.isLoading && (!isCreation || !sites.isLoading);

  const handleSubmit = async (values: RequestFormValues): Promise<unknown> => {
    try {
      let saved: RequestDetail;
      if (edited) {
        saved = asRequestDetail(
          await updateRequest({
            siteId: edited.siteId,
            requestId: edited.id,
            updateRequestRequest: toUpdateRequestRequest(values, edited.version, edited.status === "Requested"),
          }).unwrap(),
        );
        showNotification({ type: "success", message: t("materials:form.updated", { number: saved.number }) });
      } else {
        saved = asRequestDetail(await createRequest({ siteId: values.siteId, createRequestRequest: toCreateRequestRequest(values) }).unwrap());
        showNotification({ type: "success", message: t("materials:form.created", { number: saved.number }) });
        if (saved.possibleDuplicateOf) {
          showNotification({ type: "warning", message: t("materials:form.duplicateNotice", { number: saved.possibleDuplicateOf.number }) });
        }
      }
      onSaved?.(saved);
      onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  const handleSubmitGroup = async (lines: RequestFormValues[], groupNote: string): Promise<unknown> => {
    try {
      const group = await createGroup({
        siteId: lines[0]?.siteId ?? "",
        createRequestGroupRequest: toCreateRequestGroupRequest(lines, groupNote),
      }).unwrap();
      showNotification({ type: "success", message: t("materials:form.groupCreated", { number: group.number, count: group.lines.length }) });
      for (const line of group.lines) {
        if (line.possibleDuplicateOf) {
          showNotification({ type: "warning", message: t("materials:form.duplicateNotice", { number: line.possibleDuplicateOf.number }) });
        }
      }
      const first = group.lines[0];
      if (first) onSaved?.(asRequestDetail(first));
      onClose();
      return undefined;
    } catch (error) {
      return error;
    }
  };

  const defaultNeededBy = addDays(todayDateOnly(), settings.data?.defaultNeededByDays ?? DEFAULT_NEEDED_BY_DAYS);
  const activeSites = (sites.data?.items ?? []).filter((site) => site.archivedAt === null);
  const singleSiteId = activeSites.length === 1 ? (activeSites[0]?.id ?? "") : "";
  const wantedSiteId = copyOf?.siteId ?? defaultSiteId;
  const blank = emptyRequestFormValues({
    neededBy: defaultNeededBy,
    siteId: wantedSiteId && activeSites.some((site) => site.id === wantedSiteId) ? wantedSiteId : singleSiteId,
  });
  // Copie d'un produit : le formulaire est prérempli ; de plusieurs : une ligne préparée par produit.
  const copiedLines = copyOf?.lines ?? [];
  const copyBase = copyOf ? { ...blank, zoneId: copyOf.zoneId ?? "", priority: copyOf.priority } : blank;
  const initialDrafts =
    copyOf && copiedLines.length > 1 ? copiedLines.map((line) => draftLine(copyBase, line.product, line.quantity, (product) => productDisplay(product).name)) : undefined;
  const initialValues = edited
    ? requestToFormValues(edited)
    : copyOf
      ? initialDrafts
        ? copyBase
        : { ...requestToFormValues(copyOf), siteId: blank.siteId, neededBy: defaultNeededBy }
      : blank;

  return (
    <Modal
      opened
      onClose={onClose}
      size="lg"
      title={
        edited
          ? t("materials:form.editTitle", { number: edited.number })
          : copyOf
            ? t("materials:form.duplicateTitle", { number: copyOf.number })
            : t("materials:form.createTitle")
      }
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      {ready ? (
        <RequestForm
          key={edited?.version ?? "new"}
          mode={edited ? "edit" : "create"}
          initialValues={initialValues}
          sites={activeSites}
          request={edited}
          noteMaxLength={settings.data?.noteMaxLength ?? NOTE_MAX}
          onSubmit={handleSubmit}
          onSubmitGroup={edited ? undefined : handleSubmitGroup}
          initialDrafts={initialDrafts}
          templates={edited ? undefined : (draft) => <RequestTemplatesContainer {...draft} />}
          onCancel={onClose}
          onConflictReload={setEdited}
        />
      ) : (
        <Center py="xl">
          <Loader aria-label={t("common:state.loading")} />
        </Center>
      )}
    </Modal>
  );
};
