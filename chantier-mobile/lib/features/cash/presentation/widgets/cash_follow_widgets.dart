import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Montant recu du serveur, affiche tel quel : `3 500,00 DZD`, isole de gauche a droite.
String cashMoneyText(double amount) => Formatters.isolateLtr(
  '${Formatters.decimal(amount.toStringAsFixed(2))} DZD',
);

/// Ligne « libelle : valeur » des fiches de la caisse.
class CashFigure extends StatelessWidget {
  const CashFigure(this.label, this.value, {this.strong = false, super.key});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        '$label : $value',
        style: strong ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge,
      ),
    );
  }
}

/// Alertes d'une caisse ou d'une depense (les valeurs inconnues sont masquees).
class CashMarks extends StatelessWidget {
  const CashMarks(this.labels, {super.key});

  final Iterable<String?> labels;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 4,
    children: [
      for (final label in labels)
        if (label != null)
          StateBadge(
            icon: Icons.warning_amber,
            text: label,
            color: AppColors.error,
          ),
    ],
  );
}

/// Statut d'une depense, avec icone et couleur.
class CashExpenseStatusBadge extends StatelessWidget {
  const CashExpenseStatusBadge(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      'Approved' => (Icons.check_circle, AppColors.success),
      'Rejected' || 'Cancelled' => (Icons.cancel, AppColors.error),
      'NeedsInfo' => (Icons.error, AppColors.error),
      _ => (Icons.hourglass_top, AppColors.primary),
    };
    return StateBadge(
      icon: icon,
      text: cashExpenseStatusLabel(AppLocalizations.of(context), status),
      color: color,
    );
  }
}

/// Echec d'un chargement, avec « Reessayer ».
class CashLoadError extends StatelessWidget {
  const CashLoadError({required this.error, required this.onRetry, super.key});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(apiErrorMessage(l10n, error), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.actionRetry),
          ),
        ],
      ),
    );
  }
}
