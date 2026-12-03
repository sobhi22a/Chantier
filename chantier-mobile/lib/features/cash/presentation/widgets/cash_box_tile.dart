import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/terrain_styles.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Une caisse dans « Mes caisses » : chantier, statut, solde, disponible, alertes.
class CashBoxTile extends StatelessWidget {
  const CashBoxTile({required this.box, required this.onTap, super.key});

  final CashBoxRow box;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final siteName = languageCode.startsWith('ar')
        ? box.siteNameAr ?? box.siteName
        : box.siteName;
    final open = box.status == 'Open';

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
                    child: Text(siteName, style: theme.textTheme.titleMedium),
                  ),
                  StateBadge(
                    icon: open ? Icons.lock_open : Icons.lock,
                    text: cashBoxStatusLabel(l10n, box.status),
                    color: open ? AppColors.success : AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LtrText(box.number, style: context.keyValueStyle),
              const SizedBox(height: 8),
              if (box.balance != null)
                Text(
                  '${l10n.cashBoxBalanceLabel} : ${cashAmountText(box.balance!)}',
                  style: theme.textTheme.bodyLarge,
                ),
              if (box.available != null)
                Text(
                  '${l10n.cashBoxAvailableLabel} : ${cashAmountText(box.available!)}',
                  style: theme.textTheme.bodyLarge,
                ),
              if (box.marks.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    for (final mark in box.marks)
                      if (cashBoxMarkLabel(l10n, mark) != null)
                        StateBadge(
                          icon: Icons.warning_amber,
                          text: cashBoxMarkLabel(l10n, mark)!,
                          color: AppColors.error,
                        ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
