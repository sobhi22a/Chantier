import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart' as api;
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:chantier_mobile/features/materials/domain/order_planning.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';

/// Demandes a commander, passees a l'ecran de commande.
class OrderArgs {
  const OrderArgs({required this.requests, required this.bySupplier});

  final List<api.MaterialRequestResponse> requests;
  final bool bySupplier;
}

/// « A commander » (Achats, `Orders.Create`, **en ligne seulement**) : demandes validees de tous les
/// chantiers affectes, urgence puis date de besoin. On en coche jusqu'a 50 pour les commander
/// ensemble chez un fournisseur, ou les repartir chez les fournisseurs habituels. Le montant n'est
/// jamais calcule ici : le serveur le renvoie a l'apercu de la commande.
class ToOrderScreen extends StatefulWidget {
  const ToOrderScreen({required this.remote, required this.onOrder, super.key});

  final OrdersRemote remote;

  /// Ouvre la commande des demandes choisies ; renvoie les identifiants effectivement commandes.
  final Future<List<String>?> Function(
    List<api.MaterialRequestResponse> requests, {
    required bool bySupplier,
  })
  onOrder;

  @override
  State<ToOrderScreen> createState() => _ToOrderScreenState();
}

class _ToOrderScreenState extends State<ToOrderScreen> {
  final _items = <api.MaterialRequestResponse>[];
  final _chosen = <String, api.MaterialRequestResponse>{};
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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = more ? _page + 1 : 1;
      final result = await widget.remote.toOrder(page: page);
      if (!mounted) return;
      setState(() {
        if (!more) _items.clear();
        _items.addAll(result.items);
        _page = result.page;
        _total = result.totalCount;
        _loading = false;
        // Une demande qui n'est plus a commander quitte la selection.
        _chosen.removeWhere((id, _) => !_items.any((item) => item.id == id));
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _toggle(api.MaterialRequestResponse request) => setState(() {
    if (_chosen.containsKey(request.id)) {
      _chosen.remove(request.id);
    } else if (_chosen.length < orderGroupLimit) {
      _chosen[request.id] = request;
    }
  });

  Future<void> _order({required bool bySupplier}) async {
    final ordered = await widget.onOrder(
      _chosen.values.toList(),
      bySupplier: bySupplier,
    );
    if (!mounted) return;
    if (ordered != null && ordered.isNotEmpty) {
      setState(() => _chosen.removeWhere((id, _) => ordered.contains(id)));
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.toOrderTitle)),
      bottomNavigationBar: _chosen.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.toOrderSelected(_chosen.length.toString()),
                      style: theme.textTheme.titleSmall,
                    ),
                    if (_chosen.length >= orderGroupLimit)
                      Text(l10n.toOrderLimit),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => _order(bySupplier: false),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(
                          AppSizes.primaryButtonHeight,
                        ),
                      ),
                      child: Text(l10n.toOrderOrder),
                    ),
                    if (_chosen.length > 1)
                      TextButton(
                        onPressed: () => _order(bySupplier: true),
                        child: Text(l10n.toOrderSplit),
                      ),
                    TextButton(
                      onPressed: () => setState(_chosen.clear),
                      child: Text(l10n.toOrderClear),
                    ),
                  ],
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
              if (!_loading && _error == null && _items.isEmpty)
                Text(l10n.toOrderEmpty),
              for (final request in _items)
                _RequestTile(
                  request: request,
                  selected: _chosen.containsKey(request.id),
                  onTap: () => _toggle(request),
                ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (!_loading && _items.length < _total)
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

/// Nom du produit d'une demande (catalogue ou texte libre), isole pour l'affichage.
String orderProductName(
  AppLocalizations l10n,
  api.ProductRefResponse product,
  bool arabic,
) {
  final name =
      (arabic ? product.nameAr : null) ??
      product.name ??
      product.freeName ??
      '';
  return Formatters.isolateName(name);
}

/// Quantite recue du serveur, avec son unite.
String orderQuantityText(AppLocalizations l10n, api.Quantity quantity) =>
    '${Formatters.isolateLtr(Formatters.decimal(quantity.value.toString()))} '
    '${unitLabel(l10n, quantity.unit.json ?? '')}';

class _RequestTile extends StatelessWidget {
  const _RequestTile({
    required this.request,
    required this.selected,
    required this.onTap,
  });

  final api.MaterialRequestResponse request;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Card(
      child: CheckboxListTile(
        value: selected,
        onChanged: (_) => onTap(),
        title: Text(orderProductName(l10n, request.product, arabic)),
        subtitle: Text(
          '${orderQuantityText(l10n, request.quantity)}\n'
          '${Formatters.isolateLtr('${request.siteCode ?? ''} · ${request.number}')}'
          ' · ${priorityLabel(l10n, request.priority.json ?? '')}\n'
          '${l10n.toOrderNeededBy(Formatters.isolateLtr(Formatters.date(request.neededBy)))}',
        ),
        isThreeLine: true,
      ),
    );
  }
}
