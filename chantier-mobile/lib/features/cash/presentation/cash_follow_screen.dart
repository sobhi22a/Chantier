import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_open_box_sheet.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// « Suivi des caisses » (direction, en ligne) : caisses par chef avec leurs soldes, et depenses a
/// controler, et « Nouvelle caisse » avec `CashBoxes.Manage`. Alimenter et cloturer une caisse restent
/// sur le web.
class CashFollowScreen extends StatelessWidget {
  const CashFollowScreen({
    required this.remote,
    required this.canControl,
    required this.onOpenBox,
    required this.onOpenExpense,
    this.canOpen = false,
    this.onOpenAdvances,
    super.key,
  });

  final CashFollowRemote remote;

  /// Onglet « A controler » : seulement avec `CashExpenses.Control`.
  final bool canControl;
  final Future<void> Function(String boxId) onOpenBox;
  final Future<void> Function(String boxId, String expenseId) onOpenExpense;

  /// « Nouvelle caisse » : seulement avec `CashBoxes.Manage`.
  final bool canOpen;

  /// Liste des avances du mois ; absent : pas de bouton.
  final VoidCallback? onOpenAdvances;

  List<Widget> _appBarActions(AppLocalizations l10n) => [
    if (onOpenAdvances != null)
      IconButton(
        onPressed: onOpenAdvances,
        icon: const Icon(Icons.request_quote_outlined),
        tooltip: l10n.cashAdvancesTitle,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final boxes = _HoldersTab(
      remote: remote,
      onOpenBox: onOpenBox,
      canOpen: canOpen,
    );
    if (!canControl) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.cashFollowTitle),
          actions: _appBarActions(l10n),
        ),
        body: SafeArea(child: boxes),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.cashFollowTitle),
          actions: _appBarActions(l10n),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.cashFollowBoxesTab),
              Tab(text: l10n.cashFollowControlTab),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              boxes,
              _ControlTab(remote: remote, onOpenExpense: onOpenExpense),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoldersTab extends StatefulWidget {
  const _HoldersTab({
    required this.remote,
    required this.onOpenBox,
    required this.canOpen,
  });

  final CashFollowRemote remote;
  final Future<void> Function(String boxId) onOpenBox;
  final bool canOpen;

  @override
  State<_HoldersTab> createState() => _HoldersTabState();
}

class _HoldersTabState extends State<_HoldersTab>
    with AutomaticKeepAliveClientMixin {
  final _holders = <CashHolderResponse>[];
  CashHoldersResponse? _last;
  ApiException? _error;
  var _loading = true;
  var _includeClosed = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load({bool more = false}) async {
    final page = more ? (_last?.page ?? 0) + 1 : 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.remote.holders(
        includeClosed: _includeClosed,
        page: page,
      );
      if (!mounted) return;
      setState(() {
        if (!more) _holders.clear();
        _holders.addAll(result.items);
        _last = result;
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

  Future<void> _open(String boxId) async {
    await widget.onOpenBox(boxId);
    if (mounted) await _load();
  }

  Future<void> _newBox() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final opened = await showCashOpenBoxSheet(context, remote: widget.remote);
    if (opened == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.cashOpenDone(
            '${opened.cashBox.siteCode} / ${opened.cashBox.number}',
            opened.cashBox.holderName,
          ),
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final last = _last;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          if (widget.canOpen)
            FilledButton.icon(
              onPressed: _newBox,
              icon: const Icon(Icons.add),
              label: Text(l10n.cashOpenButton),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  AppSizes.primaryButtonHeight,
                ),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.cashFollowIncludeClosed),
            value: _includeClosed,
            onChanged: (value) {
              _includeClosed = value;
              unawaited(_load());
            },
          ),
          if (_error != null) CashLoadError(error: _error!, onRetry: _load),
          if (last != null) _Totals(totals: last.totals),
          if (last != null && _holders.isEmpty && !_loading)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.cashFollowEmpty, textAlign: TextAlign.center),
            ),
          for (final holder in _holders) ...[
            const SizedBox(height: 16),
            Text(
              Formatters.isolateName(holder.holderName),
              style: theme.textTheme.titleLarge,
            ),
            CashFigure(
              l10n.cashBoxBalanceLabel,
              cashMoneyText(holder.balance),
              strong: true,
            ),
            const SizedBox(height: 8),
            for (final box in holder.boxes)
              _BoxCard(box: box, onTap: () => _open(box.id)),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!_loading && last != null && _holders.length < last.totalCount)
            OutlinedButton(
              onPressed: () => _load(more: true),
              child: Text(l10n.cashFollowMore),
            ),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.totals});

  final CashHolderTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cashFollowTotals(totals.openBoxCount),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            CashFigure(
              l10n.cashBoxBalanceLabel,
              cashMoneyText(totals.balance),
              strong: true,
            ),
            CashFigure(
              l10n.cashBoxAvailableLabel,
              cashMoneyText(totals.available),
            ),
            CashFigure(
              l10n.cashFollowReceived,
              cashMoneyText(totals.receivedAmount),
            ),
            CashFigure(l10n.cashFollowSpent, cashMoneyText(totals.spentAmount)),
            CashFigure(
              l10n.cashFollowReturned,
              cashMoneyText(totals.returnedAmount),
            ),
            CashFigure(
              l10n.cashFollowToControl(totals.toControlCount),
              cashMoneyText(totals.toControlAmount),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoxCard extends StatelessWidget {
  const _BoxCard({required this.box, required this.onTap});

  final CashBoxResponse box;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final siteName = arabic ? box.siteNameAr ?? box.siteName : box.siteName;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${Formatters.isolateLtr(box.siteCode)} · $siteName',
                style: theme.textTheme.titleMedium,
              ),
              Text(Formatters.isolateLtr(box.number)),
              const SizedBox(height: 4),
              CashFigure(
                l10n.cashBoxBalanceLabel,
                cashMoneyText(box.balance),
                strong: true,
              ),
              if (box.toControlCount > 0)
                CashFigure(
                  l10n.cashFollowToControl(box.toControlCount),
                  cashMoneyText(box.toControlAmount),
                ),
              if (box.status == CashBoxStatus.closed)
                Text(cashBoxStatusLabel(l10n, 'Closed')),
              CashMarks([
                for (final mark in box.marks)
                  cashBoxMarkLabel(l10n, mark.json ?? ''),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlTab extends StatefulWidget {
  const _ControlTab({required this.remote, required this.onOpenExpense});

  final CashFollowRemote remote;
  final Future<void> Function(String boxId, String expenseId) onOpenExpense;

  @override
  State<_ControlTab> createState() => _ControlTabState();
}

class _ControlTabState extends State<_ControlTab>
    with AutomaticKeepAliveClientMixin {
  final _expenses = <CashExpenseResponse>[];
  ApiException? _error;
  var _loading = true;
  var _status = 'Submitted';
  var _page = 1;
  var _total = 0;

  @override
  bool get wantKeepAlive => true;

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
      final result = await widget.remote.toControl(status: _status, page: page);
      if (!mounted) return;
      setState(() {
        if (!more) _expenses.clear();
        _expenses.addAll(result.items);
        _page = result.page;
        _total = result.totalCount;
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

  Future<void> _open(CashExpenseResponse expense) async {
    await widget.onOpenExpense(expense.cashBoxId, expense.id);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final status in const ['Submitted', 'NeedsInfo'])
                ChoiceChip(
                  label: Text(cashExpenseStatusLabel(l10n, status)),
                  selected: _status == status,
                  onSelected: (_) {
                    _status = status;
                    _expenses.clear();
                    unawaited(_load());
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_error != null) CashLoadError(error: _error!, onRetry: _load),
          if (_expenses.isEmpty && !_loading && _error == null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.cashFollowNothingToControl,
                textAlign: TextAlign.center,
              ),
            ),
          for (final expense in _expenses)
            Card(
              child: InkWell(
                onTap: () => _open(expense),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        cashMoneyText(expense.amount),
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        Formatters.isolateName(expense.holderName),
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        (arabic ? expense.categoryNameAr : null) ??
                            expense.categoryNameFr,
                      ),
                      Text(
                        Formatters.isolateLtr(
                          '${expense.siteCode} / ${expense.number} · '
                          '${Formatters.date(expense.date)}',
                        ),
                      ),
                      const SizedBox(height: 4),
                      CashMarks([
                        for (final mark in expense.marks)
                          cashExpenseMarkLabel(l10n, mark.json ?? ''),
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!_loading && _expenses.length < _total)
            OutlinedButton(
              onPressed: () => _load(more: true),
              child: Text(l10n.cashFollowMore),
            ),
        ],
      ),
    );
  }
}
