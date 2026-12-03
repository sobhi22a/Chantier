import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Une remise (alimentation reçue ou restitution) dans le detail d'une caisse ; ouvre « Reception
/// remise » (confirmation, contestation, annulation).
class CashTransferTile extends StatelessWidget {
  const CashTransferTile({required this.view, required this.onTap, super.key});

  final CashTransferView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final row = view.row;
    final (icon, color) = switch (row.status) {
      'Confirmed' => (Icons.check_circle, AppColors.success),
      'Disputed' || 'Cancelled' => (Icons.cancel, AppColors.error),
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
                    child: Text(
                      cashTransferKindLabel(l10n, row.kind),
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
              Text(Formatters.isolateLtr(Formatters.date(row.date))),
              const SizedBox(height: 8),
              StateBadge(
                icon: icon,
                text: cashTransferStatusLabel(l10n, row.status),
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
