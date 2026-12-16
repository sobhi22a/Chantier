import { Alert, Button, Fieldset, Group, Modal, Select, Stack, Text, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { IconAlertOctagon, IconPlus, IconTrash } from "@tabler/icons-react";
import { useRef, useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import { isApiError, useDeliveriesCreateMutation, useSitesListQuery, type MaterialRequestResponse } from "@chantier-frontend/api-core";
import { usePermissions } from "@chantier-frontend/authentication";
import { pickLocalizedName, todayDateOnly, useLanguage, useQuantityFormatter, type MeasureUnitCode, useSelectableUnits } from "@chantier-frontend/i18n";
import { useNotifications } from "@chantier-frontend/user-interface";

import { deliveryUnitOptions } from "../components/DeliveryForm.component";
import { DeliveryPriceInput } from "../components/DeliveryPriceInput.component";
import { DeliveryRequestSelect } from "../components/DeliveryRequestSelect.component";
import { ProductSelect, useCatalogProduct } from "../components/ProductSelect.component";
import { SupplierSelect } from "../components/SupplierSelect.component";
import { deliveryFormSchema, emptyDeliveryFormValues, requestDefaults, toCreateDeliveryRequest } from "../types/deliveryForm.zod";
import { asDeliveryDetail, DELIVERY_NOTE_MAX, type DeliveryDetail } from "../types/deliveryTypes";

const SITES_PAGE_SIZE = 200;

/** Champs communs à toutes les lignes : un camion, un fournisseur, un bon. */
const HEADER_FIELDS: readonly string[] = ["siteId", "supplierId", "deliveryDate", "deliveryNoteNumber"];

interface Header {
  siteId: string;
  supplierId: string;
  deliveryDate: string | null;
  deliveryNoteNumber: string;
}

interface Line {
  key: string;
  /** Posé à la création de la ligne : un renvoi ne livre pas deux fois. */
  clientId: string;
  request: MaterialRequestResponse | null;
  productId: string;
  quantity: string;
  unit: MeasureUnitCode | "";
  unitPrice: string;
}

type LineErrors = Record<string, string>;

const emptyLine = (): Line => ({
  key: crypto.randomUUID(),
  clientId: crypto.randomUUID(),
  request: null,
  productId: "",
  quantity: "",
  unit: "",
  unitPrice: "",
});

const lineValues = (header: Header, line: Line) =>
  emptyDeliveryFormValues({
    ...header,
    requestId: line.request?.id ?? "",
    productMode: line.request && !line.request.product.productId ? "free" : "catalog",
    productId: line.request ? (line.request.product.productId ?? "") : line.productId,
    freeProductName: line.request?.product.freeName ?? "",
    quantity: line.quantity,
    unit: line.unit,
    unitPrice: line.unitPrice,
  });

interface DeliveryLineProps {
  number: number;
  siteId: string;
  line: Line;
  errors: LineErrors;
  /** Refus du serveur pour cette ligne (code). */
  refusal?: string;
  withPrice: boolean;
  removable: boolean;
  onChange: (changes: Partial<Line>) => void;
  onChooseRequest: (request: MaterialRequestResponse | null) => void;
  onRemove: () => void;
}

const DeliveryLine = ({ number, siteId, line, errors, refusal, withPrice, removable, onChange, onChooseRequest, onRemove }: DeliveryLineProps) => {
  const { t, i18n } = useTranslation(["materials", "errors"]);
  const { unitName } = useQuantityFormatter();
  const product = useCatalogProduct(line.request ? line.request.product.productId : line.productId || null);
  const selectable = useSelectableUnits();
  const requestUnit = line.request?.quantity.unit ?? null;
  const unitOptions = selectable(deliveryUnitOptions(requestUnit, product, line.request !== null && !line.request.product.productId), [requestUnit, line.unit]);
  const message = (key: string | undefined) => (key ? t(key as "materials:deliveries.form.unitRequired") : undefined);

  return (
    <Fieldset legend={t("materials:deliveries.group.line", { number })}>
      <Stack gap="sm">
        {refusal ? (
          <Alert color="red" variant="light" icon={<IconAlertOctagon aria-hidden />} role="alert">
            {i18n.exists(`errors:${refusal}`) ? t(`errors:${refusal}` as "errors:UNKNOWN") : t("errors:UNKNOWN")}
          </Alert>
        ) : null}
        <DeliveryRequestSelect
          siteId={siteId}
          label={t("materials:deliveries.form.request")}
          placeholder={t("materials:deliveries.form.requestPlaceholder")}
          value={line.request?.id ?? null}
          onChange={onChooseRequest}
          error={message(errors.requestId)}
        />
        {line.request ? null : (
          <ProductSelect
            label={t("materials:deliveries.form.product")}
            placeholder={t("materials:deliveries.form.productPlaceholder")}
            value={line.productId || null}
            onChange={(chosen) => onChange({ productId: chosen?.id ?? "", unit: (chosen?.defaultUnit as MeasureUnitCode | undefined) ?? "" })}
            error={message(errors.productId)}
          />
        )}
        <Group align="flex-start" grow wrap="wrap">
          <TextInput
            label={t("materials:deliveries.form.quantity")}
            required
            inputMode="decimal"
            dir="ltr"
            value={line.quantity}
            onChange={(event) => onChange({ quantity: event.currentTarget.value })}
            error={message(errors.quantity)}
          />
          <Select
            label={t("materials:deliveries.form.unit")}
            placeholder={t("materials:deliveries.form.unitPlaceholder")}
            required
            allowDeselect={false}
            data={unitOptions.map((code) => ({ value: code, label: unitName(code) }))}
            value={line.unit || null}
            onChange={(value) => onChange({ unit: (value as MeasureUnitCode | null) ?? "" })}
            error={message(errors.unit)}
          />
        </Group>
        {withPrice ? (
          <DeliveryPriceInput
            value={line.unitPrice}
            onChange={(unitPrice) => onChange({ unitPrice })}
            unit={line.unit}
            request={line.request}
            error={message(errors.unitPrice)}
          />
        ) : null}
        {removable ? (
          <Group justify="flex-end">
            <Button variant="subtle" color="red" size="compact-md" leftSection={<IconTrash size={14} aria-hidden />} onClick={onRemove}>
              {t("materials:deliveries.group.removeLine", { number })}
            </Button>
          </Group>
        ) : null}
      </Stack>
    </Fieldset>
  );
};

export interface GroupDeliveryModalContainerProps {
  /** Chantier proposé (filtre de la liste). */
  siteId?: string;
  /** « Tout livré » depuis un bon de commande : son fournisseur et une ligne par demande, avec le reste à livrer. */
  prefill?: { title: string; supplierId: string; requests: readonly MaterialRequestResponse[] };
  /** Livraisons enregistrées, rendues une seule fois à la fermeture (proposer la réception). */
  onSaved?: (saved: DeliveryDetail[]) => void;
  onClose: () => void;
}

/** Ligne préremplie d'une demande : son unité et son reste à livrer (valeurs du serveur, à corriger au besoin). */
const requestLine = (request: MaterialRequestResponse): Line => {
  const defaults = requestDefaults(request);
  return { ...emptyLine(), request, quantity: defaults.quantity ?? "", unit: defaults.unit ?? "" };
};

/**
 * Plusieurs livraisons d'un même camion : un chantier, un fournisseur, une date et un bon, puis une ligne par matériau (avec sa
 * demande ou son produit, sa quantité et, au besoin, son prix). Chaque ligne devient sa propre livraison numérotée ; les envois
 * se suivent. Une ligne refusée reste à l'écran avec son motif, les autres sont enregistrées.
 */
export const GroupDeliveryModalContainer = ({ siteId, prefill, onSaved, onClose }: GroupDeliveryModalContainerProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const { language } = useLanguage();
  const { can } = usePermissions();
  const { showNotification } = useNotifications();
  const [createDelivery] = useDeliveriesCreateMutation();
  const sites = useSitesListQuery({ pageSize: SITES_PAGE_SIZE });
  const activeSites = (sites.data?.items ?? []).filter((site) => site.archivedAt === null);
  const [header, setHeader] = useState<Header>(() => ({
    siteId: siteId ?? "",
    supplierId: prefill?.supplierId ?? "",
    deliveryDate: todayDateOnly(),
    deliveryNoteNumber: "",
  }));
  const [lines, setLines] = useState<Line[]>(() => (prefill ? prefill.requests.map(requestLine) : [emptyLine(), emptyLine()]));
  const [headerErrors, setHeaderErrors] = useState<LineErrors>({});
  const [lineErrors, setLineErrors] = useState<Record<string, LineErrors>>({});
  const [refusals, setRefusals] = useState<Record<string, string>>({});
  const [isSending, setSending] = useState(false);
  // Le numéro affiché d'une ligne ne change pas quand les précédentes sont enregistrées.
  const numbers = useRef(new Map<string, number>());
  const numberOf = (key: string) => {
    if (!numbers.current.has(key)) numbers.current.set(key, numbers.current.size + 1);
    return numbers.current.get(key) as number;
  };
  const recorded = useRef<DeliveryDetail[]>([]);
  const close = () => {
    onClose();
    if (recorded.current.length > 0) onSaved?.(recorded.current);
  };
  // Un seul chantier affecté : il est choisi d'office.
  const chosenSite = header.siteId || (activeSites.length === 1 ? (activeSites[0]?.id ?? "") : "");
  const message = (key: string | undefined) => (key ? t(key as "materials:deliveries.form.siteRequired") : undefined);

  const changeHeader = (changes: Partial<Header>) => {
    setHeader((previous) => ({ ...previous, ...changes }));
    setHeaderErrors({});
  };
  const changeLine = (key: string, changes: Partial<Line>) => {
    setLines((previous) => previous.map((line) => (line.key === key ? { ...line, ...changes } : line)));
    setLineErrors({});
    setRefusals({});
  };
  const chooseRequest = (key: string, request: MaterialRequestResponse | null) => {
    if (!request) {
      changeLine(key, { request: null, productId: "", unit: "", quantity: "" });
      return;
    }
    // Valeurs par défaut issues du serveur : unité de la demande, reste à livrer, fournisseur de la commande.
    const defaults = requestDefaults(request);
    changeLine(key, { request, quantity: defaults.quantity ?? "", unit: defaults.unit ?? "" });
    if (header.supplierId === "" && defaults.supplierId) changeHeader({ supplierId: defaults.supplierId });
  };

  const validate = () => {
    const foundHeader: LineErrors = {};
    const foundLines: Record<string, LineErrors> = {};
    const seen = new Set<string>();
    for (const line of lines) {
      const result = deliveryFormSchema.safeParse(lineValues({ ...header, siteId: chosenSite }, line));
      for (const issue of result.error?.issues ?? []) {
        const field = String(issue.path[0]);
        if (HEADER_FIELDS.includes(field)) foundHeader[field] ??= issue.message;
        else (foundLines[line.key] ??= {})[field] ??= issue.message;
      }
      if (line.request) {
        if (seen.has(line.request.id)) (foundLines[line.key] ??= {}).requestId = "materials:deliveries.group.requestTaken";
        seen.add(line.request.id);
      }
    }
    setHeaderErrors(foundHeader);
    setLineErrors(foundLines);
    return Object.keys(foundHeader).length === 0 && Object.keys(foundLines).length === 0;
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (isSending || !validate()) return;
    setSending(true);
    setRefusals({});
    const refused: Record<string, string> = {};
    for (const line of lines) {
      try {
        const saved = asDeliveryDetail(
          await createDelivery({
            siteId: chosenSite,
            createDeliveryRequest: toCreateDeliveryRequest(lineValues({ ...header, siteId: chosenSite }, line), line.clientId),
          }).unwrap(),
        );
        recorded.current.push(saved);
        showNotification({ type: "success", message: t("materials:deliveries.form.created", { number: saved.number }) });
        if (saved.unattachedReason && line.request) {
          showNotification({
            type: "warning",
            message: t("materials:deliveries.form.createdUnattached", {
              number: saved.number,
              reason: t(`materials:deliveries.unattachedReason.${saved.unattachedReason}`),
            }),
          });
        }
        if (saved.possibleDuplicateOf) {
          showNotification({ type: "warning", message: t("materials:deliveries.form.duplicateNotice", { number: saved.possibleDuplicateOf.number }) });
        }
        setLines((previous) => previous.filter((candidate) => candidate.key !== line.key));
      } catch (error) {
        refused[line.key] = isApiError(error) ? error.code : "UNKNOWN";
      }
    }
    setSending(false);
    setRefusals(refused);
    if (Object.keys(refused).length === 0) close();
  };

  return (
    <Modal
      opened
      onClose={isSending ? () => undefined : close}
      size="xl"
      title={prefill?.title ?? t("materials:deliveries.group.title")}
      closeButtonProps={{ "aria-label": t("common:actions.close") }}
    >
      <form onSubmit={(event) => void submit(event)} noValidate>
        <Stack gap="md">
          <Text>{prefill ? t("materials:deliveries.group.allIntro") : t("materials:deliveries.group.intro")}</Text>
          <Select
            label={t("materials:deliveries.form.site")}
            placeholder={t("materials:deliveries.form.sitePlaceholder")}
            required
            searchable
            allowDeselect={false}
            // Un bon de commande a son chantier.
            disabled={prefill !== undefined}
            data={activeSites.map((site) => ({ value: site.id, label: `${site.code} · ${pickLocalizedName(site, language)}` }))}
            value={chosenSite || null}
            onChange={(value) => {
              changeHeader({ siteId: value ?? "" });
              // Les demandes appartiennent au chantier : un autre chantier les retire.
              setLines((previous) => previous.map((line) => (line.request ? { ...line, request: null, quantity: "", unit: "" } : line)));
            }}
            error={message(headerErrors.siteId)}
          />
          <SupplierSelect
            label={t("materials:deliveries.form.supplier")}
            placeholder={t("materials:deliveries.form.supplierPlaceholder")}
            value={header.supplierId || null}
            onChange={(supplier) => changeHeader({ supplierId: supplier?.id ?? "" })}
            error={message(headerErrors.supplierId)}
          />
          <Group align="flex-start" grow wrap="wrap">
            <DatePickerInput
              label={t("materials:deliveries.form.date")}
              required
              maxDate={todayDateOnly()}
              valueFormat="DD/MM/YYYY"
              value={header.deliveryDate}
              onChange={(value) => changeHeader({ deliveryDate: value })}
              error={message(headerErrors.deliveryDate)}
            />
            <TextInput
              label={t("materials:deliveries.form.note")}
              maxLength={DELIVERY_NOTE_MAX}
              dir="ltr"
              value={header.deliveryNoteNumber}
              onChange={(event) => changeHeader({ deliveryNoteNumber: event.currentTarget.value })}
              error={message(headerErrors.deliveryNoteNumber)}
            />
          </Group>

          {lines.map((line) => (
            <DeliveryLine
              key={line.key}
              number={numberOf(line.key)}
              siteId={chosenSite}
              line={line}
              errors={lineErrors[line.key] ?? {}}
              refusal={refusals[line.key]}
              withPrice={can("Prices.View")}
              removable={lines.length > 1}
              onChange={(changes) => changeLine(line.key, changes)}
              onChooseRequest={(request) => chooseRequest(line.key, request)}
              onRemove={() => setLines((previous) => previous.filter((candidate) => candidate.key !== line.key))}
            />
          ))}

          <Group justify="space-between">
            <Button variant="default" leftSection={<IconPlus size={16} aria-hidden />} onClick={() => setLines((previous) => [...previous, emptyLine()])}>
              {t("materials:deliveries.group.addLine")}
            </Button>
            <Group>
              <Button variant="default" onClick={close} disabled={isSending}>
                {t("common:actions.cancel")}
              </Button>
              <Button type="submit" loading={isSending} disabled={lines.length === 0}>
                {t("materials:deliveries.group.confirm", { total: lines.length })}
              </Button>
            </Group>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
