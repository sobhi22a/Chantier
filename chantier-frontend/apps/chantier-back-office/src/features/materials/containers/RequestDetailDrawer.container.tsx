import { Button, Drawer, Group, Stack } from "@mantine/core";
import { IconArchive, IconArrowBackUp, IconCheck, IconCopy, IconLink, IconPackageImport, IconPencil, IconShoppingCart, IconTruckDelivery, IconX } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useLocation, useNavigate } from "react-router-dom";

import { useApiErrorMessage, useRequestsGetQuery } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { selectUserAuthState, useAppChantierSelector } from "@chantier-frontend/state-store";
import { GenericErrorComponent, GenericLoaderComponent } from "@chantier-frontend/user-interface";

import { BACK_OFFICE_ROUTES, newDeliveryPath, purchaseOrderPath, requestDetailPath } from "../../../app/providers/router/navigationRoutes";
import { RequestDetailView } from "../components/RequestDetailView.component";
import { requestActionsFor } from "../types/requestActions";
import { asRequestDetail, type RequestDetail } from "../types/requestTypes";
import { RequestActionsContainer, useApproveRequest, type RequestActionKind } from "./RequestActions.container";
import { RequestFormModalContainer } from "./RequestFormModal.container";
import { SubStatusPickerContainer } from "./SubStatusPicker.container";

import "../components/materials.style.scss";

export interface RequestDetailDrawerContainerProps {
  siteId: string;
  requestId: string;
  onClose: () => void;
  /** Liste qui ouvre le tiroir : on y reste en passant d'une ligne de la demande à l'autre. */
  basePath?: string;
}

/**
 * Tiroir de détail d'une demande (CA-MAT-002.2) : historique, reste et écart avec unité, et les actions que le rôle
 * permet. Une action interdite est absente, pas grisée (CA-MAT-009.1) ; le serveur refuse de toute façon.
 */
export const RequestDetailDrawerContainer = ({ siteId, requestId, onClose, basePath = BACK_OFFICE_ROUTES.MATERIAL_REQUESTS }: RequestDetailDrawerContainerProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const navigate = useNavigate();
  const { search } = useLocation();
  const { can } = usePermissions();
  const { describe } = useApiErrorMessage();
  const { userId } = useAppChantierSelector(selectUserAuthState);
  const { approveRequest, isApproving } = useApproveRequest();
  const [action, setAction] = useState<RequestActionKind | null>(null);
  const [editing, setEditing] = useState(false);
  /** La demande à dupliquer, figée à l'ouverture. */
  const [copying, setCopying] = useState<RequestDetail | null>(null);

  const { data, isLoading, isError, error, refetch } = useRequestsGetQuery({ siteId, requestId });
  const request = data ? asRequestDetail(data) : undefined;
  const available = request ? requestActionsFor(request, can, userId) : undefined;

  return (
    <Drawer
      opened
      onClose={onClose}
      position="right"
      size="xl"
      classNames={{
        header: "request-drawer__header",
        title: "request-drawer__title",
        close: "request-drawer__close",
        body: "request-drawer__body",
      }}
      title={request ? t("materials:detail.title", { number: request.number }) : t("materials:detail.loading")}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      {isLoading ? <GenericLoaderComponent /> : null}
      {isError ? <GenericErrorComponent {...describe(error)} onRetry={() => void refetch()} /> : null}

      {request && available ? (
        <Stack gap="md">
          <RequestDetailView
            request={request}
            deliveryHref={(deliverySiteId, deliveryId) => requestDetailPath(BACK_OFFICE_ROUTES.MATERIAL_DELIVERIES, deliverySiteId, deliveryId)}
            // Les filtres de la liste sont conservés en passant d'une ligne à l'autre.
            lineHref={(lineSiteId, lineId) => requestDetailPath(basePath, lineSiteId, lineId, search)}
            purchaseOrderHref={request.order?.purchaseOrderId ? purchaseOrderPath(request.siteId, request.order.purchaseOrderId) : undefined}
          />

          <SubStatusPickerContainer request={request} />

          <Group gap="xs" className="request-drawer__actions" role="group" aria-label={t("materials:detail.actions")}>
            {available.approve ? (
              <>
                <Button leftSection={<IconCheck size={16} aria-hidden />} loading={isApproving} onClick={() => void approveRequest(request)}>
                  {t("materials:actions.approve")}
                </Button>
                <Button variant="default" onClick={() => setAction("approveQuantity")}>
                  {t("materials:actions.approveWithQuantity")}
                </Button>
                <Button color="red" variant="light" leftSection={<IconX size={16} aria-hidden />} onClick={() => setAction("reject")}>
                  {t("materials:actions.reject")}
                </Button>
              </>
            ) : null}
            {available.order ? (
              <Button leftSection={<IconShoppingCart size={16} aria-hidden />} onClick={() => setAction("order")}>
                {t("materials:actions.order")}
              </Button>
            ) : null}
            {available.registerDelivery ? (
              <Button
                variant="default"
                leftSection={<IconTruckDelivery size={16} aria-hidden />}
                onClick={() => void navigate(newDeliveryPath(request.siteId, request.id))}
              >
                {t("materials:actions.registerDelivery")}
              </Button>
            ) : null}
            {available.editOrder ? (
              <Button variant="default" leftSection={<IconPencil size={16} aria-hidden />} onClick={() => setAction("editOrder")}>
                {t("materials:actions.editOrder")}
              </Button>
            ) : null}
            {available.cancelOrder ? (
              <Button color="red" variant="light" onClick={() => setAction("cancelOrder")}>
                {t("materials:actions.cancelOrder")}
              </Button>
            ) : null}
            {available.settle ? (
              <Button variant="default" onClick={() => setAction("settle")}>
                {t("materials:actions.settle")}
              </Button>
            ) : null}
            {available.receive ? (
              <Button leftSection={<IconPackageImport size={16} aria-hidden />} onClick={() => setAction("receive")}>
                {t("materials:actions.receive")}
              </Button>
            ) : null}
            {available.edit ? (
              <Button variant="default" leftSection={<IconPencil size={16} aria-hidden />} onClick={() => setEditing(true)}>
                {t("materials:actions.edit")}
              </Button>
            ) : null}
            {can("Requests.Create") ? (
              <Button variant="default" leftSection={<IconCopy size={16} aria-hidden />} onClick={() => setCopying(request)}>
                {t("materials:actions.duplicate")}
              </Button>
            ) : null}
            {available.cancel ? (
              <Button color="red" variant="light" onClick={() => setAction("cancel")}>
                {t("materials:actions.cancel")}
              </Button>
            ) : null}
            {available.linkProduct ? (
              <Button variant="default" leftSection={<IconLink size={16} aria-hidden />} onClick={() => setAction("linkProduct")}>
                {t("materials:actions.linkProduct")}
              </Button>
            ) : null}
            {available.archive ? (
              <Button variant="default" leftSection={<IconArchive size={16} aria-hidden />} onClick={() => setAction("archive")}>
                {t("materials:actions.archive")}
              </Button>
            ) : null}
            {available.restore ? (
              <Button variant="default" leftSection={<IconArrowBackUp size={16} aria-hidden />} onClick={() => setAction("restore")}>
                {t("materials:actions.restore")}
              </Button>
            ) : null}
          </Group>

          {action ? <RequestActionsContainer request={request} action={action} onClose={() => setAction(null)} /> : null}
          {editing ? <RequestFormModalContainer request={request} onClose={() => setEditing(false)} /> : null}
          {copying ? (
            <RequestFormModalContainer
              copyOf={copying}
              onSaved={(saved) => void navigate(requestDetailPath(basePath, saved.siteId, saved.id, search))}
              onClose={() => setCopying(null)}
            />
          ) : null}
        </Stack>
      ) : null}
    </Drawer>
  );
};
