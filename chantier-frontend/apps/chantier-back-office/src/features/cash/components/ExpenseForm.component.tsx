import { zodResolver } from "@hookform/resolvers/zod";
import { Alert, Anchor, Button, FileInput, Group, Input, SegmentedControl, Select, Stack, Text, Textarea, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { useDebouncedValue } from "@mantine/hooks";
import { IconAdjustments, IconAlertTriangle, IconInfoCircle, IconPhotoPlus, IconPlus, IconUserPlus } from "@tabler/icons-react";
import { useEffect, useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { useTranslation } from "react-i18next";
import { Link } from "react-router-dom";

import {
  isApiError,
  useCashExpenseChecksCheckQuery,
  useSiteTiersListQuery,
  type CashBoxResponse,
  type CashCategoryResponse,
  type CashExpenseResponse,
  type CashSettingsResponse,
} from "@chantier-frontend/api-core";
import { PERMISSIONS_RESOURCES, usePermissions } from "@chantier-frontend/authentication";
import { formatAmount, formatDateOnly, Ltr, pickLocalizedName, todayDateOnly, useLanguage } from "@chantier-frontend/i18n";
import { applyServerErrors, useFieldError, type CodeToField } from "@chantier-frontend/user-interface";

import { BACK_OFFICE_ROUTES, cashExpensePath, siteDetailPath } from "../../../app/providers/router/navigationRoutes";
import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";
import { useReasonLabel } from "../containers/useReasonLabel";
import { expenseFormSchema, expenseToFormValues, findCategory, type ExpenseFormValues } from "../types/cashForms.zod";
import { BENEFICIARY_MAX, dateDaysBefore, NOTE_MAX, OTHER_REASON, parseDinars, siteLabel } from "../types/cashTypes";
import { AmountField } from "./AmountField.component";

export interface ExpenseFormProps {
  mode: "create" | "edit";
  /** La caisse qui porte la dépense : le chantier, le solde et la date d'ouverture viennent d'elle, jamais d'une saisie. */
  box: CashBoxResponse;
  categories: readonly CashCategoryResponse[];
  settings: CashSettingsResponse;
  initialValues: ExpenseFormValues;
  /** Dépense corrigée : exclue du contrôle de doublon, et son montant déjà déduit du disponible. */
  expense?: CashExpenseResponse;
  /** Renvoie l'erreur du serveur le cas échéant ; `undefined` si l'enregistrement a réussi. */
  onSubmit: (values: ExpenseFormValues) => Promise<unknown>;
  onCancel: () => void;
  /** Conflit de version : la dépense actuelle du serveur est rechargée dans le formulaire. */
  onConflictReload?: (current: CashExpenseResponse) => void;
  /** Droit `CashCategories.Update` : « Nouvelle catégorie » et « Gérer les catégories » ne sont proposées qu'avec ces actions. */
  onNewCategory?: () => void;
  onManageCategories?: () => void;
  /** Catégorie qui vient d'être créée : choisie d'office. */
  selectCategoryId?: string;
}

const CHECK_DEBOUNCE_MS = 400;

const CODE_TO_FIELD: CodeToField<ExpenseFormValues> = {
  DATE_INVALIDE: "date",
  JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE: "noProofReasonCode",
  OUVRIER_NON_AFFECTE: "tierId",
};

/**
 * Saisie et correction d'une dépense (CA-CAI-003, 004, 005, 006) : montant en dinars, catégorie, personne payée si la catégorie
 * l'exige (choisie dans les personnes du chantier de la caisse, jamais tapée), date, photo du reçu OU motif « sans reçu », remarque.
 * Le chantier est celui de la caisse. Un solde insuffisant n'est jamais un refus : la dépense est acceptée et signalée.
 * Avertissements non bloquants : montant supérieur au disponible, date ancienne, « Déjà saisie ? ». Le serveur reste juge.
 */
export const ExpenseForm = ({
  mode,
  box,
  categories,
  settings,
  initialValues,
  expense,
  onSubmit,
  onCancel,
  onConflictReload,
  onNewCategory,
  onManageCategories,
  selectCategoryId,
}: ExpenseFormProps) => {
  const { t } = useTranslation(["cash", "common"]);
  const { language } = useLanguage();
  const fieldError = useFieldError();
  const reasonLabel = useReasonLabel();
  const { can } = usePermissions();
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [duplicateDismissed, setDuplicateDismissed] = useState(false);
  const isEdit = mode === "edit";

  const {
    register,
    control,
    handleSubmit,
    setError,
    setValue,
    reset,
    formState: { errors, isSubmitting },
  } = useForm<ExpenseFormValues>({ resolver: zodResolver(expenseFormSchema(categories)), defaultValues: initialValues });
  const values = useWatch({ control });
  useEffect(() => {
    if (selectCategoryId) setValue("categoryId", selectCategoryId, { shouldValidate: true });
  }, [selectCategoryId, setValue]);

  const category = findCategory(categories, values.categoryId ?? "");
  const requiresPerson = category?.requiresPerson === true;
  const amount = parseDinars(values.amount ?? "");
  const date = values.date ?? null;
  const proofMode = values.proofMode ?? "photo";
  const hasPhotos = values.hasPhotos === true;

  // Personnes du chantier de la caisse (CA-CAI-005.2) ; une personne absente s'ajoute au chantier, sur sa fiche.
  const canListPeople = requiresPerson && can(PERMISSIONS_RESOURCES.SITE_TIERS, "View");
  const people = useSiteTiersListQuery({ siteId: box.siteId }, { skip: !canListPeople });
  const activePeople = (people.data?.items ?? []).filter((person) => person.isActive);

  // « Déjà saisie ? » et « Déjà donné ce mois » (CA-CAI-003.9, 005.3) : sur toutes les caisses du chef, jamais bloquant.
  const [check] = useDebouncedValue(
    {
      date,
      amount: amount ?? undefined,
      categoryId: values.categoryId || undefined,
      tierId: requiresPerson && values.tierId ? values.tierId : undefined,
      beneficiaryName: !requiresPerson && values.beneficiaryName?.trim() ? values.beneficiaryName.trim() : undefined,
      excludeExpenseId: expense?.id,
    },
    CHECK_DEBOUNCE_MS,
  );
  const duplicateQuery = useCashExpenseChecksCheckQuery(check, { skip: check.date === null || check.amount === undefined || check.categoryId === undefined });
  const duplicates = (duplicateQuery.data?.duplicates ?? []).filter((candidate) => candidate.expenseId !== expense?.id);
  const advances = requiresPerson ? (duplicateQuery.data?.advancesThisMonth ?? null) : null;

  // Montant supérieur au disponible : on rappelle « en dinars ? » sans bloquer (CA-CAI-003.3, 003.4). En correction, l'ancien montant est déjà déduit.
  const available = box.available + (expense?.amount ?? 0);
  const overAvailable = amount !== null && amount > available;

  // Date ancienne : plus de `oldExpenseDays` jours en arrière, ou avant l'ouverture de la caisse (CA-CAI-003.6).
  const oldLimit = dateDaysBefore(todayDateOnly(), settings.oldExpenseDays);
  const oldDate = date !== null && (date < oldLimit || date < box.openedOn);

  const submit = async (formValues: ExpenseFormValues) => {
    setSubmitError(null);
    const error = await onSubmit(formValues);
    if (!error) return;
    const isConflict = isApiError(error) && error.code === "CONFLIT_VERSION";
    if (isConflict || !applyServerErrors(error, setError, CODE_TO_FIELD)) setSubmitError(error);
  };

  const noProofReasons = settings.reasons.noProof;
  const noteRequired = category?.requiresNote === true || (!hasPhotos && proofMode === "reason" && values.noProofReasonCode === OTHER_REASON);

  return (
    <form onSubmit={(event) => void handleSubmit(submit)(event)} noValidate>
      <Stack gap="md">
        <FormSubmitAlerts<CashExpenseResponse>
          error={submitError}
          generalTitle={t("cash:expense.generalError")}
          conflict={{
            title: t("cash:expense.conflictTitle"),
            message: (current) => t("cash:expense.conflictMessage", { name: current.updatedByName ?? "—" }),
            reloadLabel: t("cash:expense.conflictReload"),
            onReload: (current) => {
              reset(expenseToFormValues(current));
              onConflictReload?.(current);
              setSubmitError(null);
            },
          }}
        />

        <Stack gap={2}>
          <Text fz="xl" fw={800}>
            <bdi>{siteLabel(box, language)}</bdi>
          </Text>
          <Text c="dimmed">
            <Ltr>{box.siteCode} / {box.number}</Ltr>
            {" · "}
            {t("cash:expense.boxBalance")} <Ltr>{formatAmount(box.balance)}</Ltr>
          </Text>
        </Stack>

        <Controller
          control={control}
          name="amount"
          render={({ field }) => (
            <AmountField label={t("cash:form.amount")} value={field.value} onChange={field.onChange} error={fieldError(errors.amount)} autoFocus={!isEdit} />
          )}
        />
        {overAvailable ? (
          <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="status">
            {t("cash:expense.overAvailable", { available: formatAmount(available) })}
          </Alert>
        ) : null}

        <Controller
          control={control}
          name="categoryId"
          render={({ field }) => (
            <Input.Wrapper label={t("cash:form.category")} required error={fieldError(errors.categoryId)}>
              <Group gap="xs" mt={4} role="radiogroup" aria-label={t("cash:form.category")}>
                {categories.map((candidate) => {
                  const selected = field.value === candidate.id;
                  return (
                    <Button
                      key={candidate.id}
                      role="radio"
                      aria-checked={selected}
                      variant={selected ? "filled" : "default"}
                      size="md"
                      onClick={() => {
                        field.onChange(candidate.id);
                        // La personne et la remarque dépendent de la catégorie : l'ancien choix ne vaut plus.
                        if (!candidate.requiresPerson) setValue("tierId", "");
                      }}
                    >
                      {pickLocalizedName({ name: candidate.nameFr, nameAr: candidate.nameAr }, language)}
                    </Button>
                  );
                })}
              </Group>
              {onNewCategory || onManageCategories ? (
                <Group gap="xs" mt="xs">
                  {onNewCategory ? (
                    <Button variant="subtle" size="compact-md" leftSection={<IconPlus size={16} aria-hidden />} onClick={onNewCategory}>
                      {t("cash:categories.new")}
                    </Button>
                  ) : null}
                  {onManageCategories ? (
                    <Button variant="subtle" size="compact-md" leftSection={<IconAdjustments size={16} aria-hidden />} onClick={onManageCategories}>
                      {t("cash:categories.manage")}
                    </Button>
                  ) : null}
                </Group>
              ) : null}
            </Input.Wrapper>
          )}
        />

        {requiresPerson ? (
          <Stack gap="xs">
            <Controller
              control={control}
              name="tierId"
              render={({ field }) => (
                <Select
                  label={t("cash:form.person")}
                  description={t("cash:form.personHelp")}
                  placeholder={t("cash:form.personPlaceholder")}
                  required
                  searchable
                  allowDeselect={false}
                  nothingFoundMessage={t("cash:form.noPerson")}
                  data={activePeople.map((person) => ({ value: person.tierId, label: person.fullName }))}
                  error={fieldError(errors.tierId)}
                  value={field.value === "" ? null : field.value}
                  onChange={(value) => field.onChange(value ?? "")}
                />
              )}
            />
            <Anchor component={Link} to={siteDetailPath(box.siteId)} target="_blank" rel="noopener" size="sm">
              <Group gap={4} component="span">
                <IconUserPlus size={16} aria-hidden />
                {t("cash:form.addPerson")}
              </Group>
            </Anchor>
            {advances !== null ? (
              <Alert color="blue" variant="light" icon={<IconInfoCircle aria-hidden />} role="status">
                {t("cash:form.advancesThisMonth", { amount: formatAmount(advances) })}
              </Alert>
            ) : null}
          </Stack>
        ) : (
          <TextInput
            label={t("cash:form.beneficiary")}
            description={t("cash:form.beneficiaryHelp")}
            maxLength={BENEFICIARY_MAX}
            error={fieldError(errors.beneficiaryName)}
            {...register("beneficiaryName")}
          />
        )}

        <Controller
          control={control}
          name="date"
          render={({ field }) => (
            <DatePickerInput
              label={t("cash:form.expenseDate")}
              description={t("cash:form.expenseDateHelp")}
              required
              maxDate={todayDateOnly()}
              valueFormat="DD/MM/YYYY"
              error={fieldError(errors.date)}
              value={field.value}
              onChange={field.onChange}
            />
          )}
        />
        {oldDate ? (
          <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} role="status">
            {t("cash:expense.oldDate", { days: settings.oldExpenseDays })}
          </Alert>
        ) : null}

        {hasPhotos ? (
          <Alert color="gray" variant="light" icon={<IconInfoCircle aria-hidden />}>
            {t("cash:expense.photosKept")}
          </Alert>
        ) : (
          <Stack gap="xs">
            {isEdit ? null : (
              <Controller
                control={control}
                name="proofMode"
                render={({ field }) => (
                  <SegmentedControl
                    fullWidth
                    aria-label={t("cash:form.proof")}
                    value={field.value}
                    onChange={field.onChange}
                    data={[
                      { value: "photo", label: t("cash:form.withPhoto") },
                      { value: "reason", label: t("cash:form.withoutReceipt") },
                    ]}
                  />
                )}
              />
            )}
            {proofMode === "photo" && !isEdit ? (
              <Controller
                control={control}
                name="photo"
                render={({ field }) => (
                  <FileInput
                    label={t("cash:form.photo")}
                    description={t("cash:form.photoHelp")}
                    accept="image/jpeg"
                    required
                    leftSection={<IconPhotoPlus size={16} aria-hidden />}
                    error={fieldError(errors.photo)}
                    value={field.value ?? null}
                    onChange={field.onChange}
                  />
                )}
              />
            ) : (
              <Controller
                control={control}
                name="noProofReasonCode"
                render={({ field }) => (
                  <Select
                    label={t("cash:form.noProofReason")}
                    placeholder={t("cash:form.reasonPlaceholder")}
                    required
                    allowDeselect={false}
                    data={noProofReasons.map((reason) => ({ value: reason, label: reasonLabel("noProof", reason) }))}
                    error={fieldError(errors.noProofReasonCode)}
                    value={field.value === "" ? null : field.value}
                    onChange={(value) => field.onChange(value ?? "")}
                  />
                )}
              />
            )}
          </Stack>
        )}

        <Textarea
          label={t("cash:form.note")}
          description={noteRequired ? t("cash:form.noteRequiredHelp") : t("cash:form.noteHelp", { count: NOTE_MAX })}
          required={noteRequired}
          maxLength={NOTE_MAX}
          autosize
          minRows={2}
          error={fieldError(errors.note)}
          {...register("note")}
        />

        {duplicates.length > 0 && !duplicateDismissed ? (
          <Alert color="orange" variant="light" icon={<IconAlertTriangle aria-hidden />} title={t("cash:expense.duplicateTitle")} role="status">
            <Stack gap="xs" align="flex-start">
              {duplicates.map((duplicate) => (
                <Text key={duplicate.expenseId}>
                  <Anchor
                    component={Link}
                    to={cashExpensePath(BACK_OFFICE_ROUTES.CASH_MINE, duplicate.cashBoxId, duplicate.expenseId)}
                    target="_blank"
                    rel="noopener"
                    aria-label={t("cash:expense.duplicateSee", { number: duplicate.number })}
                  >
                    <Ltr>
                      {duplicate.siteCode} / {duplicate.number}
                    </Ltr>
                  </Anchor>
                  {" · "}
                  <Ltr>{formatAmount(duplicate.amount)}</Ltr>
                  {" · "}
                  <Ltr>{formatDateOnly(duplicate.date) ?? ""}</Ltr>
                </Text>
              ))}
              <Button variant="default" size="compact-md" onClick={() => setDuplicateDismissed(true)}>
                {t("cash:expense.duplicateOther")}
              </Button>
            </Stack>
          </Alert>
        ) : null}

        <Group justify="flex-end">
          <Button variant="default" onClick={onCancel} disabled={isSubmitting}>
            {t("common:actions.cancel")}
          </Button>
          <Button type="submit" loading={isSubmitting}>
            {isEdit ? t("common:actions.save") : t("cash:expense.submit")}
          </Button>
        </Group>
      </Stack>
    </form>
  );
};
