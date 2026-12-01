import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/features/materials/domain/material_settings.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Libelles des statuts choisis par l'administrateur (ADR 0020), lus dans les reglages gardes sur le telephone et
/// disponibles dans toute l'application.
class StatusLabels extends InheritedWidget {
  const StatusLabels({required this.labels, required super.child, super.key});

  final Map<String, StatusLabel> labels;

  @override
  bool updateShouldNotify(StatusLabels oldWidget) => oldWidget.labels != labels;
}

/// Nom d'un statut de demande dans la langue courante : celui choisi par l'administrateur, sinon celui de
/// l'application.
String statusText(BuildContext context, String status) {
  final l10n = AppLocalizations.of(context);
  final custom = context
      .dependOnInheritedWidgetOfExactType<StatusLabels>()
      ?.labels[status];
  final chosen = l10n.localeName.startsWith('ar') ? custom?.ar : custom?.fr;
  return chosen ?? requestStatusLabel(l10n, status);
}
