import { Alert, Button, Group, Modal, SimpleGrid, Stack, Text, Textarea, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { useDebouncedValue, useMediaQuery } from "@mantine/hooks";
import { IconAlertOctagon, IconAlertTriangle } from "@tabler/icons-react";
import { useRef, useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import {
  isApiError,
  useApiErrorMessage,
  useOrderSuggestionsLastSuppliersQuery,
  useOrderSuggestionsPricesQuery,
  useProductsGetQuery,
  usePurchaseOrdersCreateMutation,
  useRequestsLinkProductMutation,
  useSuppliersGetQuery,
  type ApiError,
  type MaterialRequestResponse,
  type OrderPreviewResponse,
  type ProductResponse,
} from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { todayDateOnly } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { ProductFormModalContainer } from "../../catalog/containers/ProductFormModal.container";
import { OrderLines, OrderPriceField, OrderTotal, type OrderLineRow } from "../components/OrderLines.component";
import { useProductDisplay } from "../components/RequestDetailView.component";
import { SupplierSelect } from "../components/SupplierSelect.component";
import {
  commonSupplierId,
  emptyOrderFormValues,
  orderFormSchema,
  ORDER_NOTE_MAX,
  parsePrice,
  priceToText,
  refusedLines,
  toCreatePurchaseOrderRequest,
  type OrderFormValues,
} from "../types/orderForm.zod";
import { daysBetween } from "../types/quantityMirror";
import { groupBySite } from "../types/requestTypes";
import { CreatedOrdersContainer, type CreatedOrder } from "./CreatedOrders.container";

/** Motifs qui se règlent sans quitter la fenêtre (prix à saisir, produit à ajouter, montant à revoir) : la ligne reste. */
const FIXABLE = new Set(["PRIX_PRODUIT_MANQUANT", "PRODUIT_HORS_CATALOGUE", "PRIX_MODIFIE", "QUANTITE_INVALIDE"]);
/** Attente après la dernière frappe d'un prix avant de demander les montants au serveur. */
const PRICE_DEBOUNCE_MS = 300;

/** Nom d'un fournisseur d'après son identifiant ; « À choisir » tant qu'aucun n'est retenu. */
const SupplierName = ({ supplierId }: { supplierId: string }) => {
  const { t } = useTranslation("materials");
  const { data } = useSuppliersGetQuery({ supplierId }, { skip: supplierId === "" });
  if (supplierId === "") {
    return (
      <Text size="sm" c="orange.9">
        {t("toOrder.split.toChoose")}
      </Text>
    );
  }
  return <bdi>{data?.name ?? "…"}</bdi>;
};

export interface GroupOrderModalContainerProps {
  /** 1 à 50 demandes validées : la fenêtre est la même pour une seule demande. */
  requests: readonly MaterialRequestResponse[];
  /** « Répartir par fournisseur habituel » : chaque produit va chez son dernier fournisseur, un bon par chantier et fournisseur. */
  bySupplier?: boolean;
  /** Fournisseur proposé quand l'historique n'en désigne aucun. */
  suggestedSupplierId?: string;
  /** Demandes commandées par cet envoi (pour les retirer de la sélection). */
  onOrdered?: (requestIds: string[]) => void;
  onClose: () => void;
}

/**
 * Commande de demandes validées chez un fournisseur, sous un bon de commande (BC-nnn, attribué par le serveur) : un bon par
 * chantier, tout ou rien. Le prix de la fiche produit est prérempli et peut être changé pour cette commande (la fiche ne
 * bouge pas) ; montants et total viennent du serveur. Une ligne sans prix se règle en ouvrant la fiche. Après
 * l'enregistrement, les bons créés s'impriment depuis la fenêtre.
 */
export const GroupOrderModalContainer = ({ requests, bySupplier = false, suggestedSupplierId, onOrdered, onClose }: GroupOrderModalContainerProps) => {
  const { t, i18n } = useTranslation(["materials", "errors", "common"]);
  const { can } = usePermissions();
  const { getMessage } = useApiErrorMessage();
  const { showNotification } = useNotifications();
  const productDisplay = useProductDisplay();
  const fullScreen = useMediaQuery("(max-width: 48em)");
  const [createPurchaseOrder] = usePurchaseOrdersCreateMutation();
  const [linkProduct] = useRequestsLinkProductMutation();
  const [values, setValues] = useState<OrderFormValues>(() => emptyOrderFormValues());
  /** `null` : l'utilisateur n'a rien choisi, le fournisseur proposé s'applique. */
  const [chosenSupplierId, setChosenSupplierId] = useState<string | null>(null);
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [refused, setRefused] = useState<Record<string, string>>({});
  /** Demandes déjà commandées ou retirées : elles ne sont plus dans le bon. */
  const [excluded, setExcluded] = useState<ReadonlySet<string>>(new Set());
  const [created, setCreated] = useState<CreatedOrder[]>([]);
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [isSending, setSending] = useState(false);
  /** Prix saisis, par demande ; une demande absente garde le prix de la fiche. */
  const [prices, setPrices] = useState<Record<string, string>>({});
  const [debouncedPrices] = useDebouncedValue(prices, PRICE_DEBOUNCE_MS);
  /** Aperçu figé pendant l'envoi : la relecture d'un bon déjà créé ne doit pas faire passer ses lignes pour refusées. */
  const [frozen, setFrozen] = useState<OrderPreviewResponse | null>(null);
  /** Fiche produit ouverte par-dessus la commande : produit existant, ou nouveau produit à rattacher à une demande. */
  const [productSheet, setProductSheet] = useState<{ request: MaterialRequestResponse; productId: string | null } | null>(null);
  /** Prix de la fiche des lignes déjà chiffrées : gardé quand un prix saisi est refusé, pour pouvoir le corriger. */
  const sheets = useRef(new Map<string, { price: number; unit: string }>());
  // Un `clientId` par bon (chantier et demandes) : un renvoi après une coupure ne commande pas deux fois.
  const clientIds = useRef(new Map<string, string>());
  // Prix, montants et référence externe : seulement avec `Prices.View`.
  const withCommercial = can("Prices.View");

  const lines = requests.filter((request) => !excluded.has(request.id));
  const finished = created.length > 0 && lines.length === 0;
  const sites = groupBySite(lines);

  const preview = useOrderSuggestionsPricesQuery(
    {
      orderPreviewRequest: {
        lines: lines.map((request) => {
          const typed = withCommercial ? parsePrice(debouncedPrices[request.id] ?? "") : null;
          return { requestId: request.id, ...(typed === null ? {} : { unitPrice: typed }) };
        }),
      },
    },
    { skip: lines.length === 0, refetchOnMountOrArgChange: true },
  );
  const shown = frozen ?? preview.currentData ?? preview.data;
  const totals = (frozen ?? preview.currentData)?.commercial;
  const previewOf = new Map(shown?.lines.map((line) => [line.requestId, line]));
  const isInvalidPrice = (requestId: string) => prices[requestId] !== undefined && parsePrice(prices[requestId] as string) === null;
  /** Les montants affichés ne correspondent pas encore à la saisie, ou un prix est illisible. */
  const pricesPending = prices !== debouncedPrices || lines.some((request) => isInvalidPrice(request.id));
  /** Motif d'une ligne : celui de l'aperçu, ou un refus du serveur qui ne se règle pas ici (déjà commandée…). */
  const problemOf = (requestId: string): string | undefined => {
    const refusal = refused[requestId];
    return previewOf.get(requestId)?.blocker ?? (refusal && !FIXABLE.has(refusal) ? refusal : undefined);
  };
  const blocked = lines.filter((request) => problemOf(request.id));
  const removable = blocked.filter((request) => !FIXABLE.has(problemOf(request.id) as string));
  const priceChanged = lines.some((request) => refused[request.id] === "PRIX_MODIFIE");
  const ready = preview.currentData !== undefined && !preview.isFetching && !pricesPending && blocked.length === 0 && lines.length > 0;

  const productIds = [...new Set(lines.flatMap((request) => (request.product.productId ? [request.product.productId] : [])))];
  const lastSuppliers = useOrderSuggestionsLastSuppliersQuery({ productId: productIds }, { skip: productIds.length === 0 });
  const lastUsed = bySupplier ? undefined : commonSupplierId(productIds, lastSuppliers.data);
  const supplierId = chosenSupplierId ?? lastUsed ?? suggestedSupplierId ?? "";
  const habitualOf = (request: MaterialRequestResponse) =>
    lastSuppliers.data?.find((last) => last.productId === request.product.productId)?.supplierId;
  /** Fournisseur d'une demande : en répartition, l'habituel de son produit ; à défaut, celui choisi dans la fenêtre. */
  const supplierOf = (request: MaterialRequestResponse) => (bySupplier ? (habitualOf(request) ?? supplierId) : supplierId);
  const needsSupplier = !bySupplier || lines.some((request) => !habitualOf(request));
  // Un bon par chantier et par fournisseur.
  const orders = [...sites].flatMap(([siteId, siteRequests]) =>
    [...new Set(siteRequests.map(supplierOf))].map((orderSupplierId) => ({
      siteId,
      supplierId: orderSupplierId,
      requests: siteRequests.filter((request) => supplierOf(request) === orderSupplierId),
    })),
  );
  // Deux chantiers peuvent avoir le même numéro : le code du chantier le précise.
  const severalSites = sites.size > 1;
  const nameOf = (request: MaterialRequestResponse) =>
    severalSites && request.siteCode ? `${request.number} (${request.siteCode})` : request.number;
  const single = !bySupplier && requests.length === 1 ? requests[0] : undefined;
  const expected = values.expectedDeliveryDate;
  const late = expected ? lines.filter((request) => daysBetween(request.neededBy, expected) > 0) : [];

  const change = (changes: Partial<OrderFormValues>) => {
    setValues((previous) => ({ ...previous, ...changes }));
    setErrors({});
  };
  const message = (key: string | undefined) => (key ? t(key as "materials:order.supplierRequired") : undefined);
  const reasonText = (code: string) => (i18n.exists(`errors:${code}`) ? t(`errors:${code}` as "errors:UNKNOWN") : t("errors:UNKNOWN"));

  const validate = () => {
    const found: Record<string, string> = {};
    const wanted = needsSupplier ? supplierId : (orders[0]?.supplierId ?? "");
    for (const issue of orderFormSchema.safeParse({ ...values, supplierId: wanted }).error?.issues ?? []) found[String(issue.path[0])] ??= issue.message;
    return found;
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSending || !ready) return;
    const found = validate();
    setErrors(found);
    if (Object.keys(found).length > 0) return;
    setSubmitError(null);
    setRefused({});
    setSending(true);
    setFrozen(preview.currentData ?? null);

    const done: CreatedOrder[] = [];
    const ordered: string[] = [];
    let refusals: Record<string, string> = {};
    let failure: ApiError | unknown = null;
    for (const { siteId, supplierId: orderSupplierId, requests: siteRequests } of orders) {
      const key = `${siteId}:${siteRequests.map((request) => request.id).join(",")}`;
      const clientId = clientIds.current.get(key) ?? crypto.randomUUID();
      clientIds.current.set(key, clientId);
      try {
        const order = await createPurchaseOrder({
          siteId,
          createPurchaseOrderRequest: toCreatePurchaseOrderRequest(
            // La référence externe vaut pour un bon : elle n'est pas répétée sur plusieurs fournisseurs.
            { ...values, supplierId: orderSupplierId, purchaseOrderNumber: bySupplier ? "" : values.purchaseOrderNumber },
            clientId,
            siteRequests.map((request) => {
              const commercial = previewOf.get(request.id)?.commercial;
              const typed = parsePrice(prices[request.id] ?? "");
              return {
                requestId: request.id,
                expectedAmount: commercial?.amount,
                // Seulement un prix différent de la fiche : sinon un changement de la fiche reste détecté.
                ...(typed !== null && typed !== commercial?.productUnitPrice ? { unitPrice: typed } : {}),
              };
            }),
            withCommercial,
          ),
        }).unwrap();
        done.push({ id: order.id, siteId, number: order.number });
        ordered.push(...siteRequests.map((request) => request.id));
        showNotification({
          type: "success",
          message: t("materials:toOrder.group.done", { bon: order.number, numbers: siteRequests.map(nameOf).join(", ") }),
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
    setFrozen(null);
    if (done.length > 0) {
      onOrdered?.(ordered);
      setCreated((previous) => [...previous, ...done]);
      setExcluded((previous) => new Set([...previous, ...ordered]));
    }
    if (failure) setSubmitError(failure);
    else if (Object.keys(refusals).length > 0) {
      setRefused(refusals);
      // L'état réel a changé (prix, commande passée ailleurs) : l'aperçu est relu.
      void preview.refetch();
    }
  };

  const removeRefused = () => {
    setExcluded((previous) => new Set([...previous, ...removable.map((request) => request.id)]));
    setRefused({});
  };

  const problem = (request: MaterialRequestResponse, code: string) => {
    const productId = previewOf.get(request.id)?.productId ?? null;
    return (
      <Stack gap={4} align="flex-start">
        <Text size="sm" c="red.8">
          {reasonText(code)}
        </Text>
        {code === "PRIX_PRODUIT_MANQUANT" && productId && withCommercial && can("Products.Update") ? (
          <Button
            size="compact-md"
            variant="light"
            aria-label={t("materials:order.openProductFor", { number: nameOf(request) })}
            onClick={() => setProductSheet({ request, productId })}
          >
            {t("materials:order.openProduct")}
          </Button>
        ) : null}
        {code === "PRODUIT_HORS_CATALOGUE" && withCommercial && can("Products.Create") && can("Requests.LinkProduct") ? (
          <Button
            size="compact-md"
            variant="light"
            aria-label={t("materials:order.addProductFor", { number: nameOf(request) })}
            onClick={() => setProductSheet({ request, productId: null })}
          >
            {t("materials:order.addProduct")}
          </Button>
        ) : null}
      </Stack>
    );
  };

  const priceField = (request: MaterialRequestResponse, sheetPrice: number, unit: string, error: string | undefined) => (
    <OrderPriceField
      label={t("materials:order.priceFieldFor", { number: nameOf(request) })}
      value={prices[request.id] ?? priceToText(sheetPrice)}
      unit={unit}
      sheetPrice={sheetPrice}
      onChange={(value) => {
        setPrices((previous) => ({ ...previous, [request.id]: value }));
        setRefused({});
      }}
      onReset={
        prices[request.id] !== undefined && parsePrice(prices[request.id] as string) !== sheetPrice
          ? () => setPrices((previous) => Object.fromEntries(Object.entries(previous).filter(([id]) => id !== request.id)))
          : undefined
      }
      error={isInvalidPrice(request.id) ? t("materials:order.priceInvalid") : error}
    />
  );

  const rows: OrderLineRow[] = lines.map((request) => {
    const code = problemOf(request.id);
    const commercial = previewOf.get(request.id)?.commercial;
    if (commercial) sheets.current.set(request.id, { price: commercial.productUnitPrice, unit: commercial.priceUnit });
    const sheet = sheets.current.get(request.id);
    // Montant trop grand à cause du prix saisi : le champ reste, avec le motif, au lieu de remplacer la ligne.
    const tooHigh = code === "QUANTITE_INVALIDE" && sheet !== undefined && prices[request.id] !== undefined;
    const typed = prices[request.id];
    // Un montant n'est montré que s'il correspond au prix affiché : jamais celui d'avant la saisie.
    const upToDate = commercial && commercial.unitPrice === (typed === undefined ? commercial.productUnitPrice : parsePrice(typed));
    return {
      id: request.id,
      number: nameOf(request),
      product: productDisplay(request.product).name,
      quantity: request.quantity,
      supplier: bySupplier ? <SupplierName supplierId={supplierOf(request)} /> : undefined,
      priceField:
        withCommercial && sheet && (!code || tooHigh) ? priceField(request, sheet.price, sheet.unit, tooHigh ? reasonText(code) : undefined) : undefined,
      amount: upToDate ? commercial.amount : null,
      problem: code && !tooHigh ? problem(request, code) : undefined,
    };
  });

  /** Rattache le produit créé à la demande : l'aperçu se relit et la ligne prend son prix. */
  const attach = async (request: MaterialRequestResponse, product: ProductResponse) => {
    try {
      await linkProduct({ siteId: request.siteId, requestId: request.id, linkProductBody: { productId: product.id } }).unwrap();
    } catch (error) {
      showNotification({ type: "error", message: getMessage(error) });
    }
  };

  const title = finished
    ? t("materials:order.done", { count: created.length })
    : single
      ? t("materials:order.createTitle", { number: single.number })
      : bySupplier
        ? t("materials:toOrder.split.title")
        : t("materials:toOrder.group.title");

  return (
    <>
      <Modal
        opened
        onClose={isSending ? () => undefined : onClose}
        size="min(1100px, 100%)"
        fullScreen={fullScreen}
        title={title}
        closeButtonProps={{ "aria-label": t("common:actions.close") }}
        // La fiche produit ouverte par-dessus garde seule le clavier.
        closeOnEscape={productSheet === null}
        trapFocus={productSheet === null}
      >
        <Stack gap="md">
          {created.length > 0 ? <CreatedOrdersContainer orders={created} /> : null}
          {finished ? (
            <Group justify="flex-end">
              <Button variant="default" onClick={onClose}>
                {t("common:actions.close")}
              </Button>
            </Group>
          ) : (
            <form onSubmit={(event) => void submit(event)} noValidate>
              <Stack gap="md">
                <FormSubmitAlerts error={submitError} generalTitle={t("materials:order.generalError")} />
                {removable.length > 0 ? (
                  <Alert color="red" variant="light" icon={<IconAlertOctagon aria-hidden />} role="alert">
                    <Stack gap="xs" align="flex-start">
                      <Text size="sm">{t("materials:toOrder.group.refused")}</Text>
                      <Button size="compact-md" variant="default" onClick={removeRefused}>
                        {t("materials:toOrder.group.removeRefused")}
                      </Button>
                    </Stack>
                  </Alert>
                ) : null}
                {priceChanged ? (
                  <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="alert">
                    {t("materials:order.priceChanged")}
                  </Alert>
                ) : null}
                {preview.isError ? (
                  <Alert color="red" variant="light" icon={<IconAlertOctagon aria-hidden />} role="alert">
                    <Stack gap="xs" align="flex-start">
                      <Text size="sm">{t("materials:order.previewError")}</Text>
                      <Button size="compact-md" variant="default" onClick={() => void preview.refetch()}>
                        {t("common:actions.refresh")}
                      </Button>
                    </Stack>
                  </Alert>
                ) : null}
                <Text>
                  {single
                    ? t("materials:order.intro")
                    : bySupplier
                      ? t("materials:toOrder.split.intro", { count: orders.length })
                      : severalSites
                        ? t("materials:toOrder.group.introSites", { total: sites.size })
                        : t("materials:toOrder.group.intro")}
                </Text>

                <SimpleGrid cols={{ base: 1, sm: 2 }} spacing="md">
                  {needsSupplier && !(bySupplier && lastSuppliers.isLoading) ? (
                    <Stack gap={4}>
                      <SupplierSelect
                        label={bySupplier ? t("materials:toOrder.split.fallback") : t("materials:order.supplier")}
                        description={bySupplier ? t("materials:toOrder.split.fallbackHelp") : undefined}
                        placeholder={t("materials:order.supplierPlaceholder")}
                        value={supplierId === "" ? null : supplierId}
                        onChange={(supplier) => {
                          setChosenSupplierId(supplier?.id ?? "");
                          setErrors({});
                        }}
                        error={message(errors.supplierId)}
                      />
                      {chosenSupplierId === null && lastUsed ? (
                        <Text size="sm" c="dimmed">
                          {t("materials:toOrder.group.lastSupplier")}
                        </Text>
                      ) : null}
                    </Stack>
                  ) : null}
                  {withCommercial && !bySupplier ? (
                    <TextInput
                      label={t("materials:order.purchaseOrderNumber")}
                      dir="ltr"
                      value={values.purchaseOrderNumber}
                      onChange={(event) => change({ purchaseOrderNumber: event.currentTarget.value })}
                      error={message(errors.purchaseOrderNumber)}
                    />
                  ) : null}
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
                </SimpleGrid>
                {late.length > 0 ? (
                  <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="status">
                    {single && expected
                      ? t("materials:order.plannedAfterNeed", { count: daysBetween(single.neededBy, expected) })
                      : t("materials:toOrder.group.late", { numbers: late.map(nameOf).join(", ") })}
                  </Alert>
                ) : null}

                <OrderLines rows={rows} showSupplier={bySupplier} showPrices={withCommercial} />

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

                <Group className="order-footer" justify="space-between" wrap="wrap">
                  <OrderTotal total={pricesPending ? undefined : totals?.total} missing={totals?.unpricedLineCount} />
                  <Group justify="flex-end">
                    <Button variant="default" onClick={onClose} disabled={isSending}>
                      {t("common:actions.cancel")}
                    </Button>
                    <Button
                      type="submit"
                      loading={isSending || preview.isFetching}
                      disabled={!ready || (bySupplier && lastSuppliers.isLoading)}
                    >
                      {single
                        ? t("materials:actions.order")
                        : bySupplier
                          ? t("materials:toOrder.split.confirm", { count: orders.length })
                          : t("materials:toOrder.group.confirm", { total: lines.length })}
                    </Button>
                  </Group>
                </Group>
              </Stack>
            </form>
          )}
        </Stack>
      </Modal>
      {productSheet ? (
        <ProductSheet
          request={productSheet.request}
          productId={productSheet.productId}
          onCreated={(product) => void attach(productSheet.request, product)}
          onClose={() => setProductSheet(null)}
        />
      ) : null}
    </>
  );
};

/** La fiche produit elle-même (seul endroit où un prix se saisit) : celle du produit, ou une nouvelle préremplie. */
const ProductSheet = ({
  request,
  productId,
  onCreated,
  onClose,
}: {
  request: MaterialRequestResponse;
  productId: string | null;
  onCreated: (product: ProductResponse) => void;
  onClose: () => void;
}) => {
  const { data } = useProductsGetQuery({ productId: productId ?? "" }, { skip: productId === null });
  if (productId !== null) return data ? <ProductFormModalContainer product={data} onClose={onClose} /> : null;
  const unit = request.quantity.unit;
  return (
    <ProductFormModalContainer
      prefill={{ nameFr: request.product.freeName ?? "", allowedUnits: [unit], defaultUnit: unit }}
      onCreated={onCreated}
      onClose={onClose}
    />
  );
};
