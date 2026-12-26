import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_boxes_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_box_tile.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// « Mes caisses » (titulaire, ADR 0023, 0026) : lue dans la base locale, jamais le reseau.
class CashBoxesScreen extends StatelessWidget {
  const CashBoxesScreen({required this.onOpen, this.onOpenAdvances, super.key});

  final void Function(CashBoxRow box) onOpen;

  /// Avances du mois (en ligne) ; absent : pas de bouton.
  final VoidCallback? onOpenAdvances;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<CashBoxesCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cashBoxesTitle),
        actions: [
          if (onOpenAdvances != null)
            IconButton(
              onPressed: onOpenAdvances,
              icon: const Icon(Icons.request_quote_outlined),
              tooltip: l10n.cashAdvancesTitle,
            ),
        ],
      ),
      body: SafeArea(
        child: !state.loaded
            ? const Center(child: CircularProgressIndicator())
            : state.boxes.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.cashBoxesEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                itemCount: state.boxes.length,
                itemBuilder: (context, index) {
                  final box = state.boxes[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CashBoxTile(
                      key: ValueKey(box.id),
                      box: box,
                      onTap: () => onOpen(box),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
