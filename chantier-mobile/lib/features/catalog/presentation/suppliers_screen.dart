import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/catalog/data/catalog_remote.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

const int suppliersPageSize = 50;

/// Fournisseurs, **en ligne** : recherche, etat, creation, modification, desactivation. Le
/// telephone n'apparait qu'avec `SupplierPhone.View`, comme sur le web.
class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({
    required this.remote,
    required this.showPhone,
    required this.canCreate,
    required this.canUpdate,
    required this.onEdit,
    this.onChanged,
    super.key,
  });

  final CatalogRemote remote;
  final bool showPhone;
  final bool canCreate;
  final bool canUpdate;

  /// Ouvre le formulaire (`null` : creation) ; renvoie `true` si le fournisseur a ete enregistre.
  final Future<bool?> Function(SupplierResponse? supplier) onEdit;

  /// Le catalogue a change : relance la synchronisation de la copie locale.
  final VoidCallback? onChanged;

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  final _items = <SupplierResponse>[];
  var _total = 0;
  var _page = 1;
  bool? _isActive;
  var _loading = true;
  var _loadingMore = false;
  ApiException? _loadError;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  String _message(ApiException error) {
    final l10n = AppLocalizations.of(context);
    return error is NetworkApiException || error is TimeoutApiException
        ? l10n.catalogOnline
        : apiErrorMessage(l10n, error);
  }

  Future<PagedResultOfSupplierResponse> _fetch(int page) =>
      widget.remote.suppliers(
        query: _search.text,
        isActive: _isActive,
        page: page,
        pageSize: suppliersPageSize,
      );

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _loadError = null;
      _page = 1;
    });
    try {
      final page = await _fetch(1);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items);
        _total = page.totalCount;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _fetch(_page + 1);
      if (!mounted) return;
      setState(() {
        _page++;
        _items.addAll(page.items);
        _total = page.totalCount;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _searchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _reload);
  }

  Future<void> _edit(SupplierResponse? supplier) async {
    final saved = await widget.onEdit(supplier);
    if (!(saved ?? false)) return;
    widget.onChanged?.call();
    await _reload();
  }

  Future<void> _toggle(SupplierResponse supplier) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _error = null);
    try {
      await widget.remote.setSupplierActive(
        supplier.id,
        active: !supplier.isActive,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            supplier.isActive
                ? l10n.suppliersDeactivated
                : l10n.suppliersActivated,
          ),
        ),
      );
      widget.onChanged?.call();
      await _reload();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _message(error));
    }
  }

  Widget _tile(AppLocalizations l10n, SupplierResponse supplier) => Card(
    key: ValueKey(supplier.id),
    child: ListTile(
      title: Text(Formatters.isolateName(supplier.name)),
      subtitle: Text(
        [
          if (widget.showPhone && (supplier.phone ?? '').isNotEmpty)
            Formatters.isolateLtr(supplier.phone!),
          l10n.supplierProductsCount(supplier.productIds.length),
          if (!supplier.isActive) l10n.productsInactiveBadge,
        ].join(' · '),
      ),
      onTap: widget.canUpdate ? () => _edit(supplier) : null,
      trailing: widget.canUpdate
          ? PopupMenuButton<String>(
              onSelected: (action) {
                if (action == 'edit') unawaited(_edit(supplier));
                if (action == 'toggle') unawaited(_toggle(supplier));
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.suppliersEdit)),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(
                    supplier.isActive
                        ? l10n.productsDeactivate
                        : l10n.productsActivate,
                  ),
                ),
              ],
            )
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.catalogSuppliers)),
      floatingActionButton: widget.canCreate
          ? FloatingActionButton.extended(
              onPressed: () => _edit(null),
              icon: const Icon(Icons.add),
              label: Text(l10n.suppliersNew),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenPadding,
          AppSizes.screenPadding,
          AppSizes.screenPadding,
          96,
        ),
        children: [
          TextField(
            controller: _search,
            onChanged: _searchChanged,
            decoration: InputDecoration(
              labelText: l10n.suppliersSearch,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in [
                (null, l10n.productsStateAll),
                (true, l10n.productsStateActive),
                (false, l10n.productsStateInactive),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: _isActive == entry.$1,
                  onSelected: (_) {
                    setState(() => _isActive = entry.$1);
                    unawaited(_reload());
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_loadError != null)
            Column(
              children: [
                Text(_message(_loadError!), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _reload,
                  child: Text(l10n.actionRetry),
                ),
              ],
            )
          else if (_items.isEmpty)
            Text(l10n.suppliersEmpty)
          else ...[
            for (final supplier in _items) _tile(l10n, supplier),
            if (_items.length < _total)
              OutlinedButton(
                onPressed: _loadingMore ? null : _loadMore,
                child: Text(l10n.catalogLoadMore),
              ),
          ],
        ],
      ),
    );
  }
}
