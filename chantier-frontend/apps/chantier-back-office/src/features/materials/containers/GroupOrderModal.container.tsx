import { Alert, Button, Group, Modal, Stack, Table, Text, Textarea, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { IconAlertOctagon, IconAlertTriangle } from "@tabler/icons-react";
import { useRef, useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import {
  isApiError,
  useOrderSuggestionsLastSuppliersQuery,
  usePurchaseOrdersCreateMutation,
  type ApiError,
  type MaterialRequestResponse,
} from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { Ltr, QuantityText, todayDateOnly, useQuantityFormatter } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { useProductDisplay } from "../components/RequestDetailView.component";
import { SupplierSelect } from "../components/SupplierSelect.component";
import {
  commonSupplierId,
  emptyOrderFormValues,
  orderFormSchema,
  ORDER_NOTE_MAX,
  parsePrice,
  refusedLines,
  toCreatePurchaseOrderRequest,
  type OrderFormValues,
} from "../types/orderForm.zod";
import { daysBetween } from "../types/quantityMirror";
import { groupBySite } from "../types/requestTypes";

export interface GroupOrderModalContainerProps {
  requests: readonly MaterialRequestResponse[];
  /** Demandes commandées par cet envoi (pour les retirer de la sélection). */
  onOrdered: (requestIds: string[]) => void;
  onClose: () => void;
}

/**
 * Plusieurs demandes validées commandées chez un même fournisseur sous un seul bon de commande (BC-nnn, attribué par le
 * serveur) : un bon par chantier, tout ou rien. Les demandes refusées sont signalées avec leur motif, à retirer avant de
 * recommencer. Le dernier fournisseur utilisé pour ces produits est proposé. Les montants sont calculés par le serveur.
 */
export const GroupOrderModalContainer = ({ requests, onOrdered, onClose }: GroupOrderModalContainerProps) => {
  const { t, i18n } = useTranslation(["materials", "errors", "common"]);
  const { can } = usePermissions();
  const { showNotification } = useNotifications();
  const { unitLabel } = useQuantityFormatter();
  const productDisplay = useProductDisplay();
  const [createPurchaseOrder] = usePurchaseOrdersCreateMutation();
  const [values, setValues] = useState<OrderFormValues>(() => emptyOrderFormValues());
  /** `null` : l'utilisateur n'a rien choisi, le fournisseur proposé s'applique. */
  const [chosenSupplierId, setChosenSupplierId] = useState<string | null>(null);
  const [prices, setPrices] = useState<Record<string, string>>({});
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [refused, setRefused] = useState<Record<string, string>>({});
  /** Demandes déjà commandées ou retirées : elles ne sont plus dans le bon. */
  const [excluded, setExcluded] = useState<ReadonlySet<string>>(new Set());
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [isSending, setSending] = useState(false);
  // Un `clientId` par bon (chantier et demandes) : un renvoi après une coupure ne commande pas deux fois.
  const clientIds = useRef(new Map<string, string>());
  // Prix et référence externe : seulement avec `Prices.View`.
  const withCommercial = can("Prices.View");

  const lines = requests.filter((request) => !excluded.has(request.id));
  const sites = groupBySite(lines);
  const productIds = [...new Set(lines.flatMap((request) => (request.product.productId ? [request.product.productId] : [])))];
  const lastSuppliers = useOrderSuggestionsLastSuppliersQuery({ productId: productIds }, { skip: productIds.length === 0 });
  const suggested = commonSupplierId(productIds, lastSuppliers.data);
  const supplierId = chosenSupplierId ?? suggested ?? "";
  // Deux chantiers peuvent avoir le même numéro : le code du chantier le précise.
  const severalSites = sites.size > 1;
  const nameOf = (request: MaterialRequestResponse) =>
    severalSites && request.siteCode ? `${request.number} (${request.siteCode})` : request.number;
  const late = values.expectedDeliveryDate
    ? lines.filter((request) => daysBetween(request.neededBy, values.expectedDeliveryDate as string) > 0)
    : [];
  const refusedCount = lines.filter((request) => refused[request.id]).length;

  const change = (changes: Partial<OrderFormValues>) => {
    setValues((previous) => ({ ...previous, ...changes }));
    setErrors({});
  };
  const message = (key: string | undefined) => (key ? t(key as "materials:order.supplierRequired") : undefined);
  const reasonText = (code: string) => (i18n.exists(`errors:${code}`) ? t(`errors:${code}` as "errors:UNKNOWN") : t("errors:UNKNOWN"));

  const validate = () => {
    const found: Record<string, string> = {};
    for (const issue of orderFormSchema.safeParse({ ...values, supplierId }).error?.issues ?? []) found[String(issue.path[0])] ??= issue.message;
    for (const request of lines) {
      const price = prices[request.id] ?? "";
      if (price.trim() !== "" && parsePrice(price) === null) found[request.id] = "materials:order.priceInvalid";
    }
    return found;
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSending || lines.length === 0) return;
    const found = validate();
    setErrors(found);
    if (Object.keys(found).length > 0) return;
    setSubmitError(null);
    setRefused({});
    setSending(true);

    const ordered: string[] = [];
    let refusals: Record<string, string> = {};
    let failure: ApiError | unknown = null;
    for (const [siteId, siteRequests] of sites) {
      const key = `${siteId}:${siteRequests.map((request) => request.id).join(",")}`;
      const clientId = clientIds.current.get(key) ?? crypto.randomUUID();
      clientIds.current.set(key, clientId);
      try {
        const created = await createPurchaseOrder({
          siteId,
          createPurchaseOrderRequest: toCreatePurchaseOrderRequest(
            { ...values, supplierId },
            clientId,
            siteRequests.map((request) => ({ requestId: request.id, price: prices[request.id] ?? "" })),
            withCommercial,
          ),
        }).unwrap();
        ordered.push(...siteRequests.map((request) => request.id));
        showNotification({
          type: "success",
          message: t("materials:toOrder.group.done", { bon: created.number, numbers: siteRequests.map(nameOf).join(", ") }),
        });
      } catch (error) {
        const lineRefusals = isApiError(error) ? refusedLines(error, siteRequests.map((request) => request.id)) : {};
        if (Object.keys(lineRefusals).length > 0) refusals = { ...refusals, ...lineRefusals };
        else {
          // Refus commun (fournisseur, date, réseau) : inutile d'essayer les autres chantiers.
          failure = error;
          break;
        }
      }
    }

    setSending(false);
    if (ordered.length > 0) {
      onOrdered(ordered);
      setExcluded((previous) => new Set([...previous, ...ordered]));
    }
    if (failure) setSubmitError(failure);
    else if (Object.keys(refusals).length > 0) setRefused(refusals);
    else onClose();
  };

  const removeRefused = () => {
    setExcluded((previous) => new Set([...previous, ...Object.keys(refused)]));
    setRefused({});
  };

  return (
    <Modal
      opened
      onClose={isSending ? () => undefined : onClose}
      size="xl"
      title={t("materials:toOrder.group.title")}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts error={submitError} generalTitle={t("materials:order.generalError")} />
          {refusedCount > 0 ? (
            <Alert color="red" variant="light" icon={<IconAlertOctagon aria-hidden />} role="alert">
              <Stack gap="xs" align="flex-start">
                <Text size="sm">{t("materials:toOrder.group.refused")}</Text>
                <Button size="compact-md" variant="default" onClick={removeRefused}>
                  {t("materials:toOrder.group.removeRefused")}
                </Button>
              </Stack>
            </Alert>
          ) : null}
          <Text>
            {severalSites ? t("materials:toOrder.group.introSites", { total: sites.size }) : t("materials:toOrder.group.intro")}
          </Text>

          <SupplierSelect
            label={t("materials:order.supplier")}
            placeholder={t("materials:order.supplierPlaceholder")}
            value={supplierId === "" ? null : supplierId}
            onChange={(supplier) => {
              setChosenSupplierId(supplier?.id ?? "");
              setErrors({});
            }}
            error={message(errors.supplierId)}
          />
          {chosenSupplierId === null && suggested ? (
            <Text size="sm" c="dimmed">
              {t("materials:toOrder.group.lastSupplier")}
            </Text>
          ) : null}
          <Group align="flex-start" grow wrap="wrap">
            <DatePickerInput
              label={t("materials:order.orderDate")}
              description={t("materials:order.dateHelp")}
              required
              maxDate={todayDateOnly()}
              valueFormat="DD/MM/YYYY"
              value={values.orderDate}
              onChange={(value) => change({ orderDate: value })}
              error={message(errors.orderDate)}
            />
            <DatePickerInput
              label={t("materials:order.expectedDate")}
              description={t("materials:order.dateHelp")}
              clearable
              minDate={values.orderDate ?? undefined}
              valueFormat="DD/MM/YYYY"
              value={values.expectedDeliveryDate}
              onChange={(value) => change({ expectedDeliveryDate: value })}
              error={message(errors.expectedDeliveryDate)}
            />
          </Group>
          {late.length > 0 ? (
            <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="status">
              {t("materials:toOrder.group.late", { numbers: late.map(nameOf).join(", ") })}
            </Alert>
          ) : null}

          <Table.ScrollContainer minWidth={560}>
            <Table>
              <Table.Thead>
                <Table.Tr>
                  <Table.Th>{t("materials:list.columns.number")}</Table.Th>
                  <Table.Th>{t("materials:list.columns.product")}</Table.Th>
                  <Table.Th>{t("materials:list.columns.quantity")}</Table.Th>
                  {withCommercial ? <Table.Th>{t("materials:order.unitPrice")}</Table.Th> : null}
                </Table.Tr>
              </Table.Thead>
              <Table.Tbody>
                {lines.map((request) => (
                  <Table.Tr key={request.id}>
                    <Table.Td fw={700}>
                      <Ltr>{nameOf(request)}</Ltr>
                      {refused[request.id] ? (
                        <Text size="sm" c="red.8">
                          {reasonText(refused[request.id] as string)}
                        </Text>
                      ) : null}
                    </Table.Td>
                    <Table.Td>
                      <bdi>{productDisplay(request.product).name}</bdi>
                    </Table.Td>
                    <Table.Td>
                      <QuantityText quantity={request.quantity} />
                    </Table.Td>
                    {withCommercial ? (
                      <Table.Td>
                        <TextInput
                          aria-label={t("materials:toOrder.group.price", {
                            number: nameOf(request),
                            unit: unitLabel(request.quantity.unit, 1),
                          })}
                          inputMode="decimal"
                          dir="ltr"
                          w={160}
                          value={prices[request.id] ?? ""}
                          onChange={(event) => {
                            const price = event.currentTarget.value;
                            setPrices((previous) => ({ ...previous, [request.id]: price }));
                            setErrors({});
                          }}
                          error={message(errors[request.id])}
                        />
                      </Table.Td>
                    ) : null}
                  </Table.Tr>
                ))}
              </Table.Tbody>
            </Table>
          </Table.ScrollContainer>

          {withCommercial ? (
            <TextInput
              label={t("materials:order.purchaseOrderNumber")}
              dir="ltr"
              value={values.purchaseOrderNumber}
              onChange={(event) => change({ purchaseOrderNumber: event.currentTarget.value })}
              error={message(errors.purchaseOrderNumber)}
            />
          ) : null}
          <Textarea
            label={t("materials:order.note")}
            description={t("materials:order.noteWarning")}
            maxLength={ORDER_NOTE_MAX}
            autosize
            minRows={2}
            value={values.note}
            onChange={(event) => change({ note: event.currentTarget.value })}
            error={message(errors.note)}
          />

          <Group justify="flex-end">
            <Button variant="default" onClick={onClose} disabled={isSending}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSending} disabled={lines.length === 0}>
              {t("materials:toOrder.group.confirm", { total: lines.length })}
            </Button>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
