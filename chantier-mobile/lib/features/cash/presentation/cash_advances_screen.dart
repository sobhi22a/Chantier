import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Avances donnees aux personnes avec l'argent des caisses, par mois (en ligne seulement) : une
/// ligne par personne avec ses chantiers, le total et la part rejetee. Aide a saisir a la main la
/// retenue sur la fiche de paie ; rien n'est retenu automatiquement.
class CashAdvancesScreen extends StatefulWidget {
  const CashAdvancesScreen({required this.remote, super.key});

  final CashFollowRemote remote;

  @override
  State<CashAdvancesScreen> createState() => _CashAdvancesScreenState();
}

class _CashAdvancesScreenState extends State<CashAdvancesScreen> {
  final _search = TextEditingController();
  late DateTime _month = () {
    final today = AlgeriaDate.today(DateTime.now());
    return DateTime(today.year, today.month);
  }();
  CashAdvancesResponse? _data;
  ApiException? _error;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _monthKey =>
      '${_month.year.toString().padLeft(4, '0')}-'
      '${_month.month.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await widget.remote.advances(
        month: _monthKey,
        query: _search.text,
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _shift(int months) {
    setState(() => _month = DateTime(_month.year, _month.month + months));
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cashAdvancesTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => _shift(-1),
                    icon: const Icon(Icons.chevron_left),
                    tooltip: l10n.cashAdvancesPreviousMonth,
                  ),
                  Expanded(
                    child: Text(
                      Formatters.isolateLtr(
                        '${_month.month.toString().padLeft(2, '0')}/${_month.year}',
                      ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _shift(1),
                    icon: const Icon(Icons.chevron_right),
                    tooltip: l10n.cashAdvancesNextMonth,
                  ),
                ],
              ),
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: l10n.cashAdvancesSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onSubmitted: (_) => _load(),
              ),
              const SizedBox(height: 8),
              Text(l10n.cashAdvancesHelp, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              if (_error != null) CashLoadError(error: _error!, onRetry: _load),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (!_loading && data != null && data.items.isEmpty)
                Text(l10n.cashAdvancesEmpty),
              if (data != null)
                for (final person in data.items)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            Formatters.isolateName(person.fullName),
                            style: theme.textTheme.titleMedium,
                          ),
                          for (final site in person.sites)
                            Text(
                              Formatters.isolateLtr(
                                '${site.siteCode} · ${cashMoneyText(site.total)}',
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            cashMoneyText(person.total),
                            style: theme.textTheme.titleMedium,
                          ),
                          if (person.rejectedTotal > 0)
                            Text(
                              l10n.cashAdvancesRejected(
                                cashMoneyText(person.rejectedTotal),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              if (data != null && data.items.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.cashAdvancesTotalAll,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          cashMoneyText(data.total),
                          style: theme.textTheme.titleLarge,
                        ),
                        if (data.rejectedTotal > 0)
                          Text(
                            l10n.cashAdvancesRejected(
                              cashMoneyText(data.rejectedTotal),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
