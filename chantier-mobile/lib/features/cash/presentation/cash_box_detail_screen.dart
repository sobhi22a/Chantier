import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_box_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_expense_tile.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_transfer_tile.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Detail d'une caisse : solde, depenses et remises, lus dans la base locale.
class CashBoxDetailScreen extends StatelessWidget {
  const CashBoxDetailScreen({
    required this.onNewExpense,
    required this.onOpenExpense,
    required this.onNewReturn,
    required this.onOpenTransfer,
    super.key,
  });

  /// « Nouvelle depense » : absent une fois la caisse fermee.
  final VoidCallback? onNewExpense;
  final void Function(CashExpenseView view) onOpenExpense;

  /// « Nouvelle restitution » : absent une fois la caisse fermee.
  final VoidCallback? onNewReturn;
  final void Function(CashTransferView view) onOpenTransfer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<CashBoxDetailCubit>().state;
    final box = state.box;

    return Scaffold(
      appBar: AppBar(title: Text(box != null ? box.number : '')),
      body: !state.loaded || box == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      children: [
                        _BoxSummary(box: box),
                        const SizedBox(height: 16),
                        Text(
                          l10n.cashBoxDetailExpensesTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (state.expenses.isEmpty)
                          Text(l10n.cashExpensesEmpty)
                        else
                          for (final expense in state.expenses)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: CashExpenseTile(
                                key: ValueKey(expense.id),
                                view: expense,
                                onTap: () => onOpenExpense(expense),
                              ),
                            ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.cashBoxDetailTransfersTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (state.transfers.isEmpty)
                          Text(l10n.cashTransfersEmpty)
                        else
                          for (final transfer in state.transfers)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: CashTransferTile(
                                key: ValueKey(transfer.id),
                                view: transfer,
                                onTap: () => onOpenTransfer(transfer),
                              ),
                            ),
                      ],
                    ),
                  ),
                  if (box.status == 'Open')
                    Padding(
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      child: Column(
                        children: [
                          if (onNewExpense != null)
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: onNewExpense,
                                icon: const Icon(Icons.add),
                                label: Text(l10n.cashNewExpense),
                              ),
                            ),
                          if (onNewReturn != null) ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: onNewReturn,
                                icon: const Icon(Icons.add),
                                label: Text(l10n.cashNewReturn),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _BoxSummary extends StatelessWidget {
  const _BoxSummary({required this.box});

  final CashBoxRow box;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LtrText(box.number, style: theme.textTheme.titleMedium),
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
                      Text(cashBoxMarkLabel(l10n, mark)!),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
