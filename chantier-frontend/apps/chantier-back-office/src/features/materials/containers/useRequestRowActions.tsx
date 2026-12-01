import { ActionIcon, Button, Group, Menu } from "@mantine/core";
import { IconArchive, IconArrowBackUp, IconCheck, IconDots, IconPackageImport, IconPencil, IconPlus, IconPrinter, IconShoppingCart, IconX } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useNavigate } from "react-router-dom";

import type { MaterialRequestResponse } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { selectUserAuthState, useAppChantierSelector } from "@chantier-frontend/state-store";

import { newDeliveryPath, purchaseOrderPath } from "../../../app/providers/router/navigationRoutes";
import { primaryActionFor, requestActionsFor, type PrimaryRequestAction } from "../types/requestActions";
import { RequestActionsContainer, useApproveRequest, type RequestActionKind } from "./RequestActions.container";

const ICONS: Record<PrimaryRequestAction, typeof IconCheck> = {
  approve: IconCheck,
  order: IconShoppingCart,
  receive: IconPackageImport,
  registerDelivery: IconPlus,
  archive: IconArchive,
  restore: IconArrowBackUp,
};

/**
 * Actions d'une ligne de demande : un seul bouton, l'étape suivante du flux selon le statut et les droits. « À valider »
 * ajoute un menu (autre quantité, refus). La liste affiche `dialog` une fois, hors du tableau.
 */
export const useRequestRowActions = () => {
  const { t } = useTranslation("materials");
  const navigate = useNavigate();
  const { can } = usePermissions();
  const { userId } = useAppChantierSelector(selectUserAuthState);
  const { approveRequest, isApproving } = useApproveRequest();
  const [chosen, setChosen] = useState<{ request: MaterialRequestResponse; action: RequestActionKind } | null>(null);

  const primaryOf = (request: MaterialRequestResponse) => primaryActionFor(request, requestActionsFor(request, can, userId));

  const run = (request: MaterialRequestResponse, action: PrimaryRequestAction) => {
    if (action === "approve") void approveRequest(request);
    else if (action === "registerDelivery") void navigate(newDeliveryPath(request.siteId, request.id));
    else setChosen({ request, action });
  };

  const printButton = (request: MaterialRequestResponse) => {
    const order = request.order;
    if (!order?.purchaseOrderId || !order.number) return null;
    const href = `${purchaseOrderPath(request.siteId, order.purchaseOrderId)}?print=1`;
    return (
      <ActionIcon variant="default" size="lg" aria-label={t("purchaseOrder.printNumber", { number: order.number })} onClick={() => void navigate(href)}>
        <IconPrinter size={16} aria-hidden />
      </ActionIcon>
    );
  };

  const renderActions = (request: MaterialRequestResponse) => {
    const primary = primaryOf(request);
    if (!primary) return printButton(request);
    const Icon = ICONS[primary];
    const label = t(`actions.${primary}`);
    return (
      <Group gap="xs" wrap="nowrap">
        <Button
          size="compact-md"
          variant={primary === "archive" || primary === "restore" ? "default" : "filled"}
          leftSection={<Icon size={14} aria-hidden />}
          loading={primary === "approve" && isApproving}
          aria-label={primary === "order" ? t("toOrder.orderRow", { number: request.number }) : `${label} ${request.number}`}
          onClick={() => run(request, primary)}
        >
          {/* Libellé court pour que le tableau tienne à l'écran ; le nom accessible reste complet. */}
          {primary === "registerDelivery" ? t("actions.deliveryShort") : label}
        </Button>
        {primary === "approve" ? (
          <Menu position="bottom-end">
            <Menu.Target>
              <ActionIcon variant="default" size="lg" aria-label={t("list.moreActions", { number: request.number })}>
                <IconDots size={16} aria-hidden />
              </ActionIcon>
            </Menu.Target>
            <Menu.Dropdown>
              <Menu.Item leftSection={<IconPencil size={16} aria-hidden />} onClick={() => setChosen({ request, action: "approveQuantity" })}>
                {t("actions.approveWithQuantity")}
              </Menu.Item>
              <Menu.Item color="red" leftSection={<IconX size={16} aria-hidden />} onClick={() => setChosen({ request, action: "reject" })}>
                {t("actions.reject")}
              </Menu.Item>
            </Menu.Dropdown>
          </Menu>
        ) : null}
        {printButton(request)}
      </Group>
    );
  };

  return {
    /** La colonne « Actions » n'est affichée que si au moins une ligne a un bouton. */
    actionsFor: (requests: readonly MaterialRequestResponse[]) =>
      requests.some((request) => primaryOf(request) !== null || Boolean(request.order?.purchaseOrderId)) ? renderActions : undefined,
    dialog: chosen ? <RequestActionsContainer request={chosen.request} action={chosen.action} onClose={() => setChosen(null)} /> : null,
  };
};
