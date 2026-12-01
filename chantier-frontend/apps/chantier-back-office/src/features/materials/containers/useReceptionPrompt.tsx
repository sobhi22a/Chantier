import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useApiErrorMessage, useLazyRequestsGetQuery, useRequestsReceiveMutation } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { useNotifications } from "@chantier-frontend/user-interface";

import { ReceiveDialog } from "../components/ReceiveDialog.component";
import type { DeliveryDetail } from "../types/deliveryTypes";

interface Pending {
  siteId: string;
  requestId: string;
  number: string;
}

/**
 * Après une ou plusieurs livraisons : pour chaque demande devenue « Livrée », demande « Réceptionner maintenant ? »
 * (CA-MAT-006.13), une à la fois. Le serveur ne réceptionne jamais de lui-même (ADR 0021) : « Plus tard » laisse la demande
 * « à réceptionner ».
 */
export const useReceptionPrompt = () => {
  const { t } = useTranslation(["materials"]);
  const { can } = usePermissions();
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const [queue, setQueue] = useState<Pending[]>([]);
  const [loadRequest] = useLazyRequestsGetQuery();
  const [receiveRequest, receiveState] = useRequestsReceiveMutation();
  const current = queue[0];

  const offer = async (saved: readonly DeliveryDetail[]) => {
    if (!can("Requests.Receive")) return;
    const found = new Map<string, Pending>();
    for (const delivery of saved) {
      const { siteId, requestId } = delivery;
      if (!requestId || found.has(requestId)) continue;
      try {
        const request = await loadRequest({ siteId, requestId }, false).unwrap();
        if (request.status === "Delivered") found.set(requestId, { siteId, requestId, number: request.number ?? delivery.requestNumber ?? "" });
      } catch {
        // La proposition de réception est un confort : la livraison est déjà enregistrée.
      }
    }
    if (found.size > 0) setQueue((previous) => [...previous, ...found.values()]);
  };

  const next = () => setQueue((previous) => previous.slice(1));

  const receive = async (pending: Pending, note: string | null) => {
    try {
      await receiveRequest({ siteId: pending.siteId, requestId: pending.requestId, receiveBody: { note } }).unwrap();
      showNotification({ type: "success", message: t("materials:receive.done", { number: pending.number }) });
    } catch (caught) {
      showNotification({ type: "error", message: getMessage(caught) });
    }
    next();
  };

  const dialog = current ? (
    <ReceiveDialog
      key={current.requestId}
      title={t("materials:receive.ask", { number: current.number })}
      cancelLabel={t("materials:receive.later")}
      noteMaxLength={200}
      loading={receiveState.isLoading}
      onConfirm={(note) => void receive(current, note)}
      onCancel={next}
    />
  ) : null;

  return { offer, dialog };
};
