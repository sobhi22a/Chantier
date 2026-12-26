import 'dart:async';

import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/catalog/data/catalog_remote.dart';
import 'package:chantier_mobile/features/catalog/domain/catalog_product.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Taille d'une page de produits.
const int productsPageSize = 50;

/// Catalogue des produits (US-MAT), **en ligne** : recherche, categorie, etat, produits sans prix ;
/// desactiver ou reactiver, jamais supprimer. Les prix, leur saisie et le filtre « sans prix »
/// demandent `Prices.View` ; creer ou modifier demande aussi `Products.Create/Update`, comme le web.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    required this.remote,
    required this.withPrices,
    required this.canCreate,
    required this.canUpdate,
    required this.onEdit,
    this.onChanged,
    super.key,
  });

  final CatalogRemote remote;
  final bool withPrices;
  final bool canCreate;
  final bool canUpdate;

  /// Ouvre le formulaire (`null` : creation) ; renvoie `true` si le produit a ete enregistre.
  final Future<bool?> Function(CatalogProduct? product) onEdit;

  /// Le catalogue a change : relance la synchronisation de la copie locale.
  final VoidCallback? onChanged;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  final _items = <CatalogProduct>[];
  var _total = 0;
  var _page = 1;
  String? _category;
  bool? _isActive;
  var _missingPrice = false;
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

  Future<CatalogProductPage> _fetch(int page) => widget.remote.products(
    query: _search.text,
    category: _category,
    isActive: _isActive,
    missingPrice: widget.withPrices && _missingPrice ? true : null,
    page: page,
    pageSize: productsPageSize,
  );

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

  Future<void> _edit(CatalogProduct? product) async {
    final saved = await widget.onEdit(product);
    if (!(saved ?? false)) return;
    widget.onChanged?.call();
    await _reload();
  }

  Future<void> _toggle(CatalogProduct product) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _error = null);
    try {
      await widget.remote.setProductActive(
        product.id,
        active: !product.isActive,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            product.isActive
                ? l10n.productsDeactivated
                : l10n.productsActivated,
          ),
        ),
      );
      widget.onChanged?.call();
      await _reload();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _message(error));
    }
  }

  Widget _filters(AppLocalizations l10n, String languageCode) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _search,
        onChanged: _searchChanged,
        decoration: InputDecoration(
          labelText: l10n.productsSearch,
          prefixIcon: const Icon(Icons.search),
        ),
      ),
      const SizedBox(height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final category in [null, ...productCategories])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(
                    category == null
                        ? l10n.productsAllCategories
                        : productCategoryLabel(l10n, category),
                  ),
                  selected: _category == category,
                  onSelected: (_) {
                    setState(() => _category = category);
                    unawaited(_reload());
                  },
                ),
              ),
          ],
        ),
      ),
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
          if (widget.withPrices)
            FilterChip(
              label: Text(l10n.productsMissingPrice),
              selected: _missingPrice,
              onSelected: (value) {
                setState(() => _missingPrice = value);
                unawaited(_reload());
              },
            ),
        ],
      ),
    ],
  );

  Widget _tile(
    AppLocalizations l10n,
    String languageCode,
    CatalogProduct product,
  ) {
    final price = product.unitPrices[product.defaultUnit];
    final subtitle = [
      productCategoryLabel(l10n, product.category),
      if (widget.withPrices)
        price == null
            ? l10n.productNoPrice
            : l10n.productPrice(
                Formatters.isolateLtr(
                  Formatters.decimal(price.toStringAsFixed(2)),
                ),
                unitLabel(l10n, product.defaultUnit),
              ),
      if (!product.isActive) l10n.productsInactiveBadge,
    ].join(' · ');
    return Card(
      key: ValueKey(product.id),
      child: ListTile(
        title: Text(Formatters.isolateName(product.name(languageCode))),
        subtitle: Text(subtitle),
        onTap: widget.canUpdate ? () => _edit(product) : null,
        trailing: widget.canUpdate
            ? PopupMenuButton<String>(
                onSelected: (action) {
                  if (action == 'edit') unawaited(_edit(product));
                  if (action == 'toggle') unawaited(_toggle(product));
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'edit', child: Text(l10n.productsEdit)),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      product.isActive
                          ? l10n.productsDeactivate
                          : l10n.productsActivate,
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.catalogProducts)),
      floatingActionButton: widget.canCreate
          ? FloatingActionButton.extended(
              onPressed: () => _edit(null),
              icon: const Icon(Icons.add),
              label: Text(l10n.productsNew),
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
          _filters(l10n, languageCode),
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
            Text(l10n.productsEmpty)
          else ...[
            for (final product in _items) _tile(l10n, languageCode, product),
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
