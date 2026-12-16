import { zodResolver } from "@hookform/resolvers/zod";
import { Alert, Button, Group, SegmentedControl, Select, Stack, Text, Textarea, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { IconAlertTriangle, IconLock, IconPlus } from "@tabler/icons-react";
import { useState, type ReactNode } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { useTranslation } from "react-i18next";

import { isApiError, type ProductResponse, type RequestTemplateResponse, type SiteResponse } from "@chantier-frontend/api-core";
import { MEASURE_UNITS, pickLocalizedName, todayDateOnly, useLanguage, useQuantityFormatter, useSelectableUnits } from "@chantier-frontend/i18n";
import { applyServerErrors, useFieldError, useNotifications, type CodeToField } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { equivalenceFor, milliToText, normalizeQuantityText, parseMilli } from "../types/quantityMirror";
import {
  isBlankLine,
  lineErrors,
  MAX_LINES,
  nextLineValues,
  requestFormSchema,
  requestToFormValues,
  type RequestFormValues,
} from "../types/requestForm.zod";
import { templateDrafts } from "../types/requestTemplates";
import { REQUEST_PRIORITIES, type RequestDetail } from "../types/requestTypes";
import { ProductSelect, useCatalogProduct } from "./ProductSelect.component";
import { RecentProducts } from "./RecentProducts.component";
import { useProductDisplay } from "./RequestDetailView.component";
import { RequestDraftLines, type DraftLine } from "./RequestDraftLines.component";
import { ZoneSelect } from "./ZoneSelect.component";

export interface RequestFormProps {
  mode: "create" | "edit";
  initialValues: RequestFormValues;
  /** Chantiers proposés à la création (affectés et non archivés). */
  sites: readonly SiteResponse[];
  /** Demande modifiée : après la validation, produit, quantité, unité et zone sont verrouillés. */
  request?: RequestDetail;
  noteMaxLength: number;
  onSubmit: (values: RequestFormValues) => Promise<unknown>;
  /** Création de plusieurs produits sous un seul numéro ; absente en modification. */
  onSubmitGroup?: (lines: RequestFormValues[], groupNote: string) => Promise<unknown>;
  onCancel: () => void;
  onConflictReload?: (current: RequestDetail) => void;
  /** Lignes préparées à l'ouverture (copie d'une demande de plusieurs produits). */
  initialDrafts?: readonly DraftLine[];
  /** Modèles de demande, à la création : la saisie en cours et de quoi y ajouter les lignes d'un modèle. */
  templates?: (draft: TemplateSlot) => ReactNode;
}

export interface TemplateSlot {
  siteChosen: boolean;
  /** Produits complets de la saisie (lignes ajoutées, puis la ligne en cours si elle est remplie). */
  lines: RequestFormValues[];
  onApply: (template: RequestTemplateResponse) => void;
}

const CODE_TO_FIELD: CodeToField<RequestFormValues> = {
  QUANTITE_INVALIDE: "quantity",
  QUANTITE_ENTIERE_REQUISE: "quantity",
  UNITE_OBLIGATOIRE: "unit",
  UNITE_NON_AUTORISEE: "unit",
  DATE_INVALIDE: "neededBy",
  ZONE_HORS_CHANTIER: "zoneId",
  PRODUIT_INACTIF: "productId",
};

/**
 * Formulaire de demande (création et modification) : produit du catalogue ou « Autre produit », quantité avec son unité
 * (liste, jamais un texte libre), zone, date de besoin au calendrier, urgence, remarque. À la création, « Ajouter un autre
 * produit » met la ligne de côté : toutes partent ensemble sous un seul numéro. Le client affiche l'équivalence
 * (« 300 sacs = 15 T ») à titre indicatif ; le serveur décide de tout.
 */
export const RequestForm = ({
  mode,
  initialValues,
  sites,
  request,
  noteMaxLength,
  onSubmit,
  onSubmitGroup,
  onCancel,
  onConflictReload,
  initialDrafts,
  templates,
}: RequestFormProps) => {
  const { t } = useTranslation(["materials", "common"]);
  const { language } = useLanguage();
  const { quantityText, unitName } = useQuantityFormatter();
  const selectable = useSelectableUnits();
  const productDisplay = useProductDisplay();
  const { showNotification } = useNotifications();
  const fieldError = useFieldError();
  const [submitError, setSubmitError] = useState<unknown>(null);
  const locked = request !== undefined && request.status !== "Requested";
  const [drafts, setDrafts] = useState<DraftLine[]>(() => [...(initialDrafts ?? [])]);
  const [groupNote, setGroupNote] = useState("");
  const [isSendingDrafts, setIsSendingDrafts] = useState(false);
  const canAddLines = mode === "create" && onSubmitGroup !== undefined;

  const {
    register,
    control,
    handleSubmit,
    setError,
    setValue,
    reset,
    getValues,
    formState: { errors, isSubmitting },
  } = useForm<RequestFormValues>({ resolver: zodResolver(requestFormSchema), defaultValues: initialValues });

  const values = useWatch({ control });
  const productMode = values.productMode ?? "catalog";
  const productId = values.productId ?? "";
  const siteId = values.siteId ?? "";
  const catalogProduct = useCatalogProduct(productMode === "catalog" ? productId : null);

  const submitLines = async (lines: RequestFormValues[]) => {
    if (!onSubmitGroup) return;
    setSubmitError(null);
    setIsSendingDrafts(true);
    const error = await onSubmitGroup(lines, groupNote);
    setIsSendingDrafts(false);
    if (error) setSubmitError(error);
  };

  const submit = async (formValues: RequestFormValues) => {
    if (drafts.length > 0) return submitLines([...drafts.map((draft) => draft.values), formValues]);
    setSubmitError(null);
    const error = await onSubmit(formValues);
    if (!error) return;
    const isConflict = isApiError(error) && error.code === "CONFLIT_VERSION";
    if (isConflict || !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  const chooseProduct = (product: ProductResponse | null) => {
    setValue("productId", product?.id ?? "", { shouldValidate: true });
    // L'unité du catalogue est préremplie ; elle se choisit toujours dans la liste des unités autorisées du produit.
    setValue("unit", product ? product.defaultUnit : "", { shouldValidate: true });
  };

  // Unité désactivée : plus proposée, sauf si elle est déjà choisie.
  const unitOptions = selectable(productMode === "catalog" ? (catalogProduct?.allowedUnits ?? []) : [...MEASURE_UNITS], [values.unit]);

  // Équivalence indicative (ADR 0014) : jamais un chiffre qui fait foi ; absente quand elle n'a pas de sens.
  const quantityTextValue = normalizeQuantityText(values.quantity ?? "");
  const milli = quantityTextValue === null ? null : parseMilli(quantityTextValue);
  const unit = values.unit ?? "";
  const equivalent =
    milli !== null && milli > 0n && unit !== "" && productMode === "catalog" && catalogProduct
      ? equivalenceFor({ milli, unit }, catalogProduct.bagMassKg === null ? null : String(catalogProduct.bagMassKg))
      : null;

  const neededBy = values.neededBy ?? null;
  const isPast = neededBy !== null && neededBy < todayDateOnly();

  const siteOptions = sites.map((site) => ({ value: site.id, label: `${site.code} · ${pickLocalizedName(site, language)}` }));

  const addLine = (formValues: RequestFormValues) => {
    const productName =
      formValues.productMode === "free"
        ? formValues.freeProductName.trim()
        : catalogProduct
          ? pickLocalizedName({ name: catalogProduct.nameFr, nameAr: catalogProduct.nameAr }, language)
          : "";
    setDrafts((previous) => [...previous, { key: crypto.randomUUID(), productName, values: formValues }]);
    setSubmitError(null);
    reset(nextLineValues(formValues));
  };

  // La ligne en cours restée vide n'empêche pas d'envoyer les lignes déjà ajoutées.
  const sendForm = (event: React.FormEvent) => {
    event.preventDefault();
    if (drafts.length > 0 && isBlankLine(getValues())) void submitLines(drafts.map((draft) => draft.values));
    else void handleSubmit(submit)(event);
  };

  const applyTemplate = (template: RequestTemplateResponse) => {
    const current = getValues();
    const room = MAX_LINES - drafts.length - (isBlankLine(current) ? 0 : 1);
    const added = templateDrafts(template, current, room, (product) => productDisplay(product).name);
    setDrafts((previous) => [...previous, ...added.drafts]);
    setSubmitError(null);
    if (added.inactive > 0) showNotification({ type: "warning", message: t("materials:templates.skipped", { count: added.inactive }) });
    if (added.full) showNotification({ type: "warning", message: t("materials:templates.full") });
  };

  const current = requestFormSchema.safeParse(values);
  const completeLines = [...drafts.map((draft) => draft.values), ...(current.success ? [current.data] : [])];

  const refused = drafts.length > 0 && isApiError(submitError) ? lineErrors(submitError) : [];
  const lineName = (index: number) => drafts[index]?.productName ?? catalogProduct?.nameFr ?? values.freeProductName ?? "";
  const total = drafts.length + (isBlankLine({ ...initialValues, ...values } as RequestFormValues) ? 0 : 1);

  return (
    <form onSubmit={sendForm} noValidate>
      <Stack gap="md">
        {refused.length > 0 ? (
          <Alert color="red" variant="light" icon={<IconAlertTriangle aria-hidden />} role="alert" title={t("materials:form.linesRefused")}>
            {refused.map(({ index, reasons }) => (
              <Text size="sm" key={index}>
                {t("materials:form.lineRefused", {
                  line: index + 1,
                  product: lineName(index),
                  reason: reasons.map((reason) => (/^[A-Z_]+$/.test(reason) ? t(`errors:${reason}`, { defaultValue: reason }) : reason)).join(" "),
                })}
              </Text>
            ))}
          </Alert>
        ) : null}

        <FormSubmitAlerts<RequestDetail>
          error={refused.length > 0 ? null : submitError}
          generalTitle={t("materials:form.generalError")}
          conflict={{
            title: t("materials:form.conflictTitle"),
            message: (current) => t("materials:form.conflictMessage", { name: current.updatedByName ?? "—" }),
            reloadLabel: t("materials:form.conflictReload"),
            onReload: (current) => {
              reset(requestToFormValues(current));
              onConflictReload?.(current);
              setSubmitError(null);
            },
          }}
        />

        {locked ? (
          <Alert color="blue" variant="light" icon={<IconLock aria-hidden />} role="note">
            {t("materials:form.locked")}
          </Alert>
        ) : null}

        {mode === "create" ? (
          <Controller
            control={control}
            name="siteId"
            render={({ field }) => (
              <Select
                label={t("materials:form.site")}
                placeholder={t("materials:form.sitePlaceholder")}
                required
                searchable
                allowDeselect={false}
                // Toutes les lignes sont du même chantier : les retirer pour en changer.
                disabled={drafts.length > 0}
                description={drafts.length > 0 ? t("materials:form.siteLocked") : undefined}
                data={siteOptions}
                error={fieldError(errors.siteId)}
                value={field.value === "" ? null : field.value}
                onChange={(value) => {
                  field.onChange(value ?? "");
                  // La zone appartient au chantier : un autre chantier remet la zone à zéro.
                  setValue("zoneId", "");
                }}
              />
            )}
          />
        ) : null}

        {canAddLines && templates ? templates({ siteChosen: siteId !== "", lines: completeLines, onApply: applyTemplate }) : null}

        {drafts.length > 0 ? (
          <RequestDraftLines lines={drafts} onRemove={(key) => setDrafts((previous) => previous.filter((draft) => draft.key !== key))} />
        ) : null}

        {canAddLines && siteId !== "" && productMode === "catalog" ? (
          <RecentProducts
            siteId={siteId}
            onPick={(recent) => {
              setValue("productId", recent.productId, { shouldValidate: true });
              setValue("unit", recent.unit, { shouldValidate: true });
            }}
          />
        ) : null}

        <SegmentedControl
          fullWidth
          aria-label={t("materials:form.product")}
          disabled={locked}
          value={productMode}
          onChange={(value) => {
            setValue("productMode", value === "free" ? "free" : "catalog", { shouldValidate: false });
            setValue("unit", "");
            setValue("productId", "");
          }}
          data={[
            { value: "catalog", label: t("materials:form.catalogProduct") },
            { value: "free", label: t("materials:form.otherProduct") },
          ]}
        />

        {productMode === "catalog" ? (
          <ProductSelect
            label={t("materials:form.product")}
            placeholder={t("materials:form.productPlaceholder")}
            value={productId === "" ? null : productId}
            onChange={chooseProduct}
            disabled={locked}
            activeOnly={!locked}
            error={fieldError(errors.productId)}
          />
        ) : (
          <TextInput
            label={t("materials:form.freeProductName")}
            description={t("materials:form.freeProductHelp")}
            required
            disabled={locked}
            error={fieldError(errors.freeProductName)}
            {...register("freeProductName")}
          />
        )}

        <Group align="flex-start" grow wrap="wrap">
          <TextInput
            label={t("materials:form.quantity")}
            description={t("materials:form.quantityHelp")}
            required
            disabled={locked}
            inputMode="decimal"
            dir="ltr"
            error={fieldError(errors.quantity)}
            {...register("quantity")}
          />
          <Controller
            control={control}
            name="unit"
            render={({ field }) => (
              <Select
                label={t("materials:form.unit")}
                placeholder={t("materials:form.unitPlaceholder")}
                required
                allowDeselect={false}
                disabled={locked}
                // Les unités se choisissent dans la liste du référentiel, jamais en texte libre.
                data={unitOptions.map((code) => ({ value: code, label: unitName(code) }))}
                error={fieldError(errors.unit)}
                value={field.value === "" ? null : field.value}
                onChange={(value) => field.onChange(value ?? "")}
              />
            )}
          />
        </Group>

        {equivalent && milli !== null && unit !== "" ? (
          <Text size="sm" aria-live="polite">
            {t("materials:form.equivalence", {
              from: quantityText({ value: Number(milliToText(milli)), unit }),
              to: quantityText({ value: Number(milliToText(equivalent.milli)), unit: equivalent.unit }),
            })}
          </Text>
        ) : null}

        <Controller
          control={control}
          name="zoneId"
          render={({ field }) => (
            <ZoneSelect
              siteId={siteId}
              label={t("materials:form.zone")}
              placeholder={siteId === "" ? t("materials:form.zoneNeedsSite") : t("materials:form.zonePlaceholder")}
              value={field.value === "" ? null : field.value}
              onChange={(value) => field.onChange(value ?? "")}
              disabled={locked}
              error={fieldError(errors.zoneId)}
            />
          )}
        />

        <Controller
          control={control}
          name="neededBy"
          render={({ field }) => (
            <DatePickerInput
              label={t("materials:form.neededBy")}
              description={t("materials:form.neededByHelp")}
              required
              valueFormat="DD/MM/YYYY"
              error={fieldError(errors.neededBy)}
              value={field.value}
              onChange={field.onChange}
            />
          )}
        />
        {isPast ? (
          <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="status">
            {t("materials:form.pastDate")}
          </Alert>
        ) : null}

        <Controller
          control={control}
          name="priority"
          render={({ field }) => (
            <SegmentedControl
              fullWidth
              aria-label={t("materials:form.priority")}
              value={field.value}
              onChange={field.onChange}
              data={REQUEST_PRIORITIES.map((priority) => ({ value: priority, label: t(`materials:priority.${priority}`) }))}
            />
          )}
        />

        <Textarea
          label={t("materials:form.note")}
          description={t("materials:form.noteCounter", { count: noteMaxLength })}
          maxLength={noteMaxLength}
          autosize
          minRows={2}
          error={fieldError(errors.note)}
          {...register("note")}
        />

        {drafts.length > 0 ? (
          <Textarea
            label={t("materials:form.groupNote")}
            description={t("materials:form.noteCounter", { count: noteMaxLength })}
            maxLength={noteMaxLength}
            autosize
            minRows={2}
            value={groupNote}
            onChange={(event) => setGroupNote(event.currentTarget.value)}
          />
        ) : null}

        <Group justify="space-between">
          {canAddLines ? (
            <Button
              type="button"
              variant="light"
              leftSection={<IconPlus size={16} aria-hidden />}
              disabled={isSubmitting || isSendingDrafts || drafts.length >= MAX_LINES - 1}
              onClick={() => void handleSubmit(addLine)()}
            >
              {t("materials:form.addLine")}
            </Button>
          ) : (
            <span />
          )}
          <Group>
            <Button variant="default" onClick={onCancel} disabled={isSubmitting || isSendingDrafts}>
              {t("common:actions.cancel")}
            </Button>
            <Button type="submit" loading={isSubmitting || isSendingDrafts}>
              {mode !== "create" ? t("common:actions.save") : drafts.length === 0 ? t("common:actions.create") : t("materials:form.createLines", { count: total })}
            </Button>
          </Group>
        </Group>
      </Stack>
    </form>
  );
};
