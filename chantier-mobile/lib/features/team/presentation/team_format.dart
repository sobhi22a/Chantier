import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';

/// `48.0` -> `48` ; `48.5` -> `48,5` (texte seulement, aucune arithmetique).
String numberText(double value) {
  final text = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();
  return Formatters.decimal(text);
}

/// Quantite avec son unite, nombre isole de gauche a droite : `48 m²`.
String quantityText(AppLocalizations l10n, double value, MeasureUnit unit) =>
    '${Formatters.isolateLtr(numberText(value))} '
    '${unitLabel(l10n, unit.json ?? '')}';

String taskStatusLabel(AppLocalizations l10n, WorkTaskStatus status) =>
    switch (status) {
      WorkTaskStatus.planned => l10n.taskStatusPlanned,
      WorkTaskStatus.inProgress => l10n.taskStatusInProgress,
      WorkTaskStatus.done => l10n.taskStatusDone,
      WorkTaskStatus.accepted => l10n.taskStatusAccepted,
      WorkTaskStatus.cancelled => l10n.taskStatusCancelled,
      WorkTaskStatus.$unknown => '',
    };

/// Metier dans la langue de l'interface (arabe s'il existe).
String tradeName(String languageCode, String nameFr, String? nameAr) =>
    languageCode == 'ar' && nameAr != null && nameAr.trim().isNotEmpty
    ? nameAr
    : nameFr;

/// Unites proposees pour un travail (comme le web ; le serveur accepte tout le referentiel).
const List<MeasureUnit> workUnits = [
  MeasureUnit.m2,
  MeasureUnit.ml,
  MeasureUnit.m3,
  MeasureUnit.u,
  MeasureUnit.kg,
  MeasureUnit.pj,
  MeasureUnit.h,
  MeasureUnit.ft,
];

/// `48,5` ou `48.5` -> 48.5 ; vide, nul ou illisible -> `null` (le serveur reste juge).
double? parseQuantityInput(String text) {
  final trimmed = text.trim();
  if (!RegExp(r'^\d{1,9}(?:[.,]\d{1,3})?$').hasMatch(trimmed)) return null;
  final value = double.tryParse(trimmed.replaceAll(',', '.'));
  return value != null && value > 0 ? value : null;
}
