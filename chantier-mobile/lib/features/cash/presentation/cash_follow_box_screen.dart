import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_box_actions.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Fiche d'une caisse vue par la direction (en ligne) : soldes, remises en cours et journal. Une
/// depense s'ouvre depuis le journal. Avec `CashBoxes.Manage` ([canManage]) : alimenter, constater
/// une restitution, regler le seuil, cloturer, et traiter les remises en cours (memes regles que
/// le back-office web).
class CashFollowBoxScreen extends StatefulWidget {
  const CashFollowBoxScreen({
    required this.remote,
    required this.boxId,
    required this.onOpenExpense,
    this.canManage = false,
    this.userId,
    super.key,
  });

  final CashFollowRemote remote;
  final String boxId;
  final bool canManage;

  /// Utilisateur connecte : jamais d'action de la direction sur sa propre caisse.
  final String? userId;
  final Future<void> Function(String expenseId) onOpenExpense;

  @override
  State<CashFollowBoxScreen> createState() => _CashFollowBoxScreenState();
}

class _CashFollowBoxScreenState extends State<CashFollowBoxScreen> {
  CashBoxDetailResponse? _detail;
  final _lines = <CashLedgerLine>[];
  ApiException? _error;
  var _loading = true;
  var _page = 1;
  var _total = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load({bool more = false}) async {
    final page = more ? _page + 1 : 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = more ? _detail! : await widget.remote.box(widget.boxId);
      final ledger = await widget.remote.ledger(widget.boxId, page: page);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        if (!more) _lines.clear();
        _lines.addAll(ledger.items);
        _page = ledger.page;
        _total = ledger.totalCount;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  void _done(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    unawaited(_load());
  }

  Future<void> _fund(CashBoxResponse box) async {
    final l10n = AppLocalizations.of(context);
    final result = await showCashTransferSheet(
      context,
      remote: widget.remote,
      box: box,
      observed: false,
    );
    if (result == null || !mounted) return;
    _done(
      l10n.cashFollowFundDone(
        Formatters.isolateLtr(result.transfer.number),
        cashMoneyText(result.transfer.amount),
      ),
    );
  }

  Future<void> _observedReturn(CashBoxResponse box) async {
    final l10n = AppLocalizations.of(context);
    final result = await showCashTransferSheet(
      context,
      remote: widget.remote,
      box: box,
      observed: true,
    );
    if (result == null || !mounted) return;
    _done(
      l10n.cashFollowObservedReturnDone(
        Formatters.isolateLtr(result.transfer.number),
        cashMoneyText(result.transfer.amount),
      ),
    );
  }

  Future<void> _threshold(CashBoxResponse box) async {
    final l10n = AppLocalizations.of(context);
    final updated = await showCashThresholdSheet(
      context,
      remote: widget.remote,
      box: box,
    );
    if (updated != null && mounted) _done(l10n.cashFollowThresholdDone);
  }

  Future<void> _close(CashBoxDetailResponse detail) async {
    final l10n = AppLocalizations.of(context);
    final closed = await showCashCloseDialog(
      context,
      remote: widget.remote,
      box: detail.cashBox,
      blockers: detail.closureBlockers,
    );
    if (closed && mounted) _done(l10n.cashFollowCloseDone);
  }

  Future<void> _cancelFunding(CashTransferResponse transfer) async {
    final l10n = AppLocalizations.of(context);
    final done = await showCashNoteSheet(
      context,
      title: l10n.cashFollowFundingCancel,
      hint: l10n.cashFollowFundingCancelNote,
      confirmLabel: l10n.cashFollowFundingCancel,
      submit: (note) =>
          widget.remote.cancelFunding(widget.boxId, transfer.id, note: note),
    );
    if (done && mounted) _done(l10n.cashFollowFundingCancelDone);
  }

  Future<void> _disputeReturn(CashTransferResponse transfer) async {
    final l10n = AppLocalizations.of(context);
    final done = await showCashNoteSheet(
      context,
      title: l10n.cashFollowReturnDispute,
      hint: l10n.cashFollowReturnDisputeNote,
      confirmLabel: l10n.cashTransferActionDispute,
      submit: (note) =>
          widget.remote.disputeReturn(widget.boxId, transfer.id, note: note),
    );
    if (done && mounted) _done(l10n.cashFollowReturnDisputeDone);
  }

  Future<void> _cancelReturn(CashTransferResponse transfer) async {
    final l10n = AppLocalizations.of(context);
    final done = await showCashNoteSheet(
      context,
      title: l10n.cashFollowReturnCancel,
      hint: l10n.cashFollowReturnCancelNote,
      confirmLabel: l10n.cashFollowReturnCancel,
      submit: (note) =>
          widget.remote.cancelReturn(widget.boxId, transfer.id, note: note),
    );
    if (done && mounted) _done(l10n.cashFollowReturnCancelDone);
  }

  Future<void> _confirmReturn(CashTransferResponse transfer) async {
    final l10n = AppLocalizations.of(context);
    try {
      await widget.remote.confirmReturn(widget.boxId, transfer.id);
      if (mounted) _done(l10n.cashFollowReturnConfirmDone);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is NetworkApiException || error is TimeoutApiException
                ? l10n.cashFollowNeedsNetwork
                : apiErrorMessage(l10n, error),
          ),
        ),
      );
    }
  }

  List<Widget> _transferActions(
    AppLocalizations l10n,
    CashBoxResponse box,
    CashTransferResponse transfer,
  ) {
    if (!widget.canManage) return const [];
    final holder = widget.userId != null && box.holderUserId == widget.userId;
    final waiting = transfer.status == CashTransferStatus.awaitingConfirmation;
    final disputed = transfer.status == CashTransferStatus.disputed;
    if (transfer.kind == CashTransferKind.funding) {
      return [
        if (waiting || disputed)
          TextButton(
            onPressed: () => _cancelFunding(transfer),
            child: Text(l10n.cashFollowFundingCancel),
          ),
      ];
    }
    return [
      if (waiting && !holder) ...[
        FilledButton(
          onPressed: () => _confirmReturn(transfer),
          child: Text(l10n.cashFollowReturnConfirm),
        ),
        TextButton(
          onPressed: () => _disputeReturn(transfer),
          child: Text(l10n.cashTransferActionDispute),
        ),
      ],
      if (disputed)
        TextButton(
          onPressed: () => _cancelReturn(transfer),
          child: Text(l10n.cashFollowReturnCancel),
        ),
    ];
  }

  Widget _actions(AppLocalizations l10n, CashBoxDetailResponse detail) {
    final box = detail.cashBox;
    final open = box.status == CashBoxStatus.open;
    final holder = widget.userId != null && box.holderUserId == widget.userId;
    if (!widget.canManage || !open) return const SizedBox.shrink();
    final holderDisabled = box.marks.any(
      (mark) => mark.json == 'HolderDisabled',
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!holder && !holderDisabled)
                FilledButton.icon(
                  onPressed: () => _fund(box),
                  icon: const Icon(Icons.add_card_outlined),
                  label: Text(l10n.cashFollowFund),
                ),
              if (!holder)
                OutlinedButton.icon(
                  onPressed: () => _observedReturn(box),
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: Text(l10n.cashFollowObservedReturn),
                ),
              OutlinedButton.icon(
                onPressed: () => _threshold(box),
                icon: const Icon(Icons.flag_outlined),
                label: Text(l10n.cashFollowThreshold),
              ),
              if (!holder)
                OutlinedButton.icon(
                  onPressed: () => _close(detail),
                  icon: const Icon(Icons.lock_outline),
                  label: Text(l10n.cashFollowClose),
                ),
            ],
          ),
          if (!holder && holderDisabled)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l10n.cashFollowHolderDisabled),
            ),
        ],
      ),
    );
  }

  Future<void> _open(CashLedgerLine line) async {
    await widget.onOpenExpense(line.id);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          detail == null
              ? ''
              : Formatters.isolateLtr(
                  '${detail.cashBox.siteCode} / ${detail.cashBox.number}',
                ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            children: [
              if (_error != null) CashLoadError(error: _error!, onRetry: _load),
              if (detail != null) ...[
                _Summary(box: detail.cashBox),
                _actions(l10n, detail),
                if (detail.pendingTransfers.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.cashFollowPendingTransfers,
                    style: theme.textTheme.titleMedium,
                  ),
                  for (final transfer in detail.pendingTransfers)
                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ListTile(
                            title: Text(cashMoneyText(transfer.amount)),
                            subtitle: Text(
                              '${cashTransferKindLabel(l10n, transfer.kind.json ?? '')}'
                              ' · ${Formatters.isolateLtr('${transfer.number} · ${Formatters.date(transfer.date)}')}\n'
                              '${cashTransferStatusLabel(l10n, transfer.status.json ?? '')}',
                            ),
                            isThreeLine: true,
                          ),
                          if (_transferActions(
                            l10n,
                            detail.cashBox,
                            transfer,
                          ).isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _transferActions(
                                  l10n,
                                  detail.cashBox,
                                  transfer,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                Text(l10n.cashFollowLedger, style: theme.textTheme.titleMedium),
                if (_lines.isEmpty && !_loading)
                  Text(l10n.cashFollowLedgerEmpty),
                for (final line in _lines)
                  _LedgerTile(
                    line: line,
                    onTap: line.kind == CashLedgerKind.expense
                        ? () => _open(line)
                        : null,
                  ),
              ],
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (!_loading && _lines.length < _total)
                OutlinedButton(
                  onPressed: () => _load(more: true),
                  child: Text(l10n.cashFollowMore),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.box});

  final CashBoxResponse box;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Formatters.isolateName(box.holderName),
              style: theme.textTheme.titleLarge,
            ),
            Text(cashBoxStatusLabel(l10n, box.status.json ?? '')),
            const SizedBox(height: 8),
            CashFigure(
              l10n.cashBoxBalanceLabel,
              cashMoneyText(box.balance),
              strong: true,
            ),
            CashFigure(
              l10n.cashBoxAvailableLabel,
              cashMoneyText(box.available),
            ),
            CashFigure(
              l10n.cashFollowReceived,
              cashMoneyText(box.receivedAmount),
            ),
            CashFigure(l10n.cashFollowSpent, cashMoneyText(box.spentAmount)),
            CashFigure(
              l10n.cashFollowReturned,
              cashMoneyText(box.returnedAmount),
            ),
            CashFigure(
              l10n.cashFollowToControl(box.toControlCount),
              cashMoneyText(box.toControlAmount),
            ),
            CashFigure(
              l10n.cashFollowRejected,
              cashMoneyText(box.rejectedAmount),
            ),
            if (box.lastHolderOperationAt != null)
              CashFigure(
                l10n.cashFollowLastOperation,
                Formatters.isolateLtr(
                  Formatters.dateTime(box.lastHolderOperationAt!),
                ),
              ),
            const SizedBox(height: 8),
            CashMarks([
              for (final mark in box.marks)
                cashBoxMarkLabel(l10n, mark.json ?? ''),
            ]),
          ],
        ),
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile({required this.line, this.onTap});

  final CashLedgerLine line;

  /// Seules les depenses ont une fiche.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final expense = line.kind == CashLedgerKind.expense;
    final label = expense
        ? (arabic ? line.categoryNameAr : null) ?? line.categoryNameFr ?? ''
        : cashTransferKindLabel(l10n, line.kind.json ?? '');
    final sign = line.effect > 0 ? '+ ' : (line.effect < 0 ? '- ' : '');
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$sign${cashMoneyText(line.amount)}',
                style: theme.textTheme.titleMedium,
              ),
              Text(label, style: theme.textTheme.bodyLarge),
              if (line.beneficiaryName != null)
                Text(Formatters.isolateName(line.beneficiaryName!)),
              Text(
                Formatters.isolateLtr(
                  '${line.number} · ${Formatters.date(line.date)}',
                ),
              ),
              CashFigure(
                l10n.cashFollowBalanceAfter,
                cashMoneyText(line.balanceAfter),
              ),
              if (expense)
                CashExpenseStatusBadge(line.status)
              else
                Text(cashTransferStatusLabel(l10n, line.status)),
              CashMarks([
                for (final mark in line.marks)
                  cashExpenseMarkLabel(l10n, mark.json ?? ''),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
