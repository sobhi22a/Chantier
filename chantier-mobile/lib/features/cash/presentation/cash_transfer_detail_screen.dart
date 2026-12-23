import 'dart:async';

import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/cash/domain/cash_settings.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_transfer_detail_cubit.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart'
    show QueueResult;
import 'package:chantier_mobile/features/materials/presentation/widgets/reason_sheet.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_widgets.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/text_prompt_dialog.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Detail d'une remise : alimentation a **confirmer** ou **contester** (reçue d'avance), ou
/// restitution a **annuler** avant qu'elle ne soit traitee (ADR 0023, 0026, « Reception remise »).
class CashTransferDetailScreen extends StatefulWidget {
  const CashTransferDetailScreen({
    required this.userId,
    required this.repository,
    this.onReview,
    super.key,
  });

  final String userId;
  final CashRepository repository;

  /// « A verifier » : une saisie de cette remise est refusee ou en conflit.
  final void Function(CashTransferView view)? onReview;

  @override
  State<CashTransferDetailScreen> createState() =>
      _CashTransferDetailScreenState();
}

class _CashTransferDetailScreenState extends State<CashTransferDetailScreen> {
  bool _busy = false;
  CashSettings _settings = const CashSettings();

  @override
  void initState() {
    super.initState();
    unawaited(_loadSettings());
  }

  Future<void> _loadSettings() async {
    final settings = await widget.repository.settings();
    if (mounted) setState(() => _settings = settings);
  }

  Future<void> _confirm() async {
    final view = context.read<CashTransferDetailCubit>().state.view;
    if (view == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final result = await widget.repository.confirmFunding(
      view: view,
      userId: widget.userId,
      clientId: generateClientId(),
      label: cashAmountText(view.row.amount),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    unawaited(HapticFeedback.mediumImpact());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == QueueResult.queued
              ? l10n.cashTransferConfirmed
              : l10n.cashExpenseAlreadyQueued,
        ),
      ),
    );
  }

  Future<void> _dispute() async {
    final view = context.read<CashTransferDetailCubit>().state.view;
    if (view == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final reason = await showReasonSheet(
      context,
      title: l10n.cashTransferDisputeTitle,
      reasons: _settings.reasons['fundingDispute'] ?? const ['Other'],
      confirmLabel: l10n.cashTransferDisputeConfirm,
      noteMaxLength: _settings.noteMaxLength,
      labelFor: cashReasonLabel,
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    final result = await widget.repository.disputeFunding(
      view: view,
      userId: widget.userId,
      clientId: generateClientId(),
      label: cashAmountText(view.row.amount),
      reasonCode: reason.code,
      reasonNote: reason.note,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    unawaited(HapticFeedback.mediumImpact());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == QueueResult.queued
              ? l10n.cashTransferDisputed
              : l10n.cashExpenseAlreadyQueued,
        ),
      ),
    );
  }

  Future<void> _cancel() async {
    final view = context.read<CashTransferDetailCubit>().state.view;
    if (view == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final note = await showTextPromptDialog(
      context,
      title: l10n.cashTransferCancelTitle,
      hint: l10n.cashTransferCancelHint,
      confirmLabel: l10n.cashTransferActionCancel,
    );
    if (note == null || !mounted) return;
    setState(() => _busy = true);
    final result = await widget.repository.cancelReturn(
      view: view,
      userId: widget.userId,
      clientId: generateClientId(),
      label: cashAmountText(view.row.amount),
      reasonNote: note,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    unawaited(HapticFeedback.mediumImpact());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == QueueResult.queued
              ? l10n.cashTransferCancelled
              : l10n.cashExpenseAlreadyQueued,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = context.watch<CashTransferDetailCubit>().state;
    final view = state.view;

    if (!state.loaded || view == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cashBoxDetailTransfersTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final row = view.row;
    final canRespond =
        row.kind == 'Funding' && row.status == 'AwaitingConfirmation';
    final canCancel =
        row.kind == 'Return' &&
        (row.status == 'AwaitingConfirmation' || row.status == 'Disputed');

    return Scaffold(
      appBar: AppBar(title: LtrText(row.number ?? l10n.requestPendingSend)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          children: [
            Text(
              cashTransferKindLabel(l10n, row.kind),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              cashAmountText(row.amount),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(Formatters.isolateLtr(Formatters.date(row.date))),
            const SizedBox(height: 8),
            Text(
              '${l10n.cashTransferPaymentModeLabel} : '
              '${cashPaymentModeLabel(l10n, row.paymentMode)}',
            ),
            if (row.reference != null) ...[
              const SizedBox(height: 4),
              Text('${l10n.cashTransferReferenceLabel} : ${row.reference}'),
            ],
            if (row.note != null) ...[
              const SizedBox(height: 8),
              Text(row.note!),
            ],
            const SizedBox(height: 12),
            StateBadge(
              icon: Icons.info,
              text: cashTransferStatusLabel(l10n, row.status),
              color: AppColors.primary,
            ),
            if (view.needsCheck && widget.onReview != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FilledButton(
                  onPressed: () => widget.onReview!(view),
                  child: Text(l10n.pendingView),
                ),
              ),
            if (row.disputeNote != null) ...[
              const SizedBox(height: 16),
              Text(row.disputeNote!),
            ],
            if (row.cancelNote != null) ...[
              const SizedBox(height: 16),
              Text(row.cancelNote!),
            ],
            const SizedBox(height: 24),
            if (canRespond) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _confirm,
                  child: Text(l10n.cashTransferActionConfirm),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _busy ? null : _dispute,
                  child: Text(l10n.cashTransferActionDispute),
                ),
              ),
            ],
            if (canCancel)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _busy ? null : _cancel,
                  child: Text(l10n.cashTransferActionCancel),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
