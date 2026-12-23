import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Une depense dans le detail d'une caisse : numero (ou « en attente »), montant, categorie,
/// date, statut.
class CashExpenseTile extends StatelessWidget {
  const CashExpenseTile({required this.view, required this.onTap, super.key});

  final CashExpenseView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final row = view.row;
    final category = languageCode.startsWith('ar')
        ? row.categoryNameAr ?? row.categoryNameFr
        : row.categoryNameFr;
    final (icon, color) = switch (row.status) {
      'Approved' => (Icons.check_circle, AppColors.success),
      'Rejected' || 'Cancelled' => (Icons.cancel, AppColors.error),
      'NeedsInfo' => (Icons.error, AppColors.error),
      _ => (Icons.hourglass_top, AppColors.primary),
    };

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: row.number != null
                        ? LtrText(
                            row.number!,
                            style: theme.textTheme.titleSmall,
                          )
                        : Text(
                            l10n.requestPendingSend,
                            style: theme.textTheme.titleSmall,
                          ),
                  ),
                  Text(
                    cashAmountText(row.amount),
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(category, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 4),
              Text(Formatters.isolateLtr(Formatters.date(row.date))),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  StateBadge(
                    icon: icon,
                    text: cashExpenseStatusLabel(l10n, row.status),
                    color: color,
                  ),
                  if (view.isNotYetSent)
                    StateBadge(
                      icon: Icons.cloud_upload,
                      text: l10n.requestPendingSend,
                      color: AppColors.primary,
                    ),
                  if (view.needsCheck)
                    StateBadge(
                      icon: Icons.error,
                      text: l10n.requestNeedsCheck,
                      color: AppColors.error,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
