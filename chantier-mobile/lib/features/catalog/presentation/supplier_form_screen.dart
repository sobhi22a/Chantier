import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/catalog/data/catalog_remote.dart';
import 'package:chantier_mobile/features/catalog/domain/catalog_product.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Creation et modification d'un fournisseur (avec `version`), **en ligne** : nom, telephone
/// (affiche et saisi seulement avec `SupplierPhone.View`) et produits fournis. Renvoie `true`
/// (via `pop`) une fois enregistre.
class SupplierFormScreen extends StatefulWidget {
  const SupplierFormScreen({
    required this.remote,
    required this.canEditPhone,
    this.supplier,
    super.key,
  });

  final CatalogRemote remote;
  final bool canEditPhone;
  final SupplierResponse? supplier;

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  SupplierResponse? _supplier;
  Set<String> _productIds = {};
  List<CatalogProduct> _products = const [];
  var _submitted = false;
  var _saving = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _fill(widget.supplier);
    unawaited(_loadProducts());
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _fill(SupplierResponse? supplier) {
    _supplier = supplier;
    if (supplier == null) return;
    _name.text = supplier.name;
    _phone.text = supplier.phone ?? '';
    _productIds = supplier.productIds.toSet();
  }

  Future<void> _loadProducts() async {
    try {
      final page = await widget.remote.products(pageSize: 200);
      if (mounted) setState(() => _products = page.items);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _message(error));
    }
  }

  String _message(ApiException error) {
    final l10n = AppLocalizations.of(context);
    return error is NetworkApiException || error is TimeoutApiException
        ? l10n.catalogOnline
        : apiErrorMessage(l10n, error);
  }

  bool get _phoneValid =>
      !widget.canEditPhone ||
      _phone.text.trim().isEmpty ||
      supplierPhonePattern.hasMatch(_phone.text.trim());

  Future<void> _pickProducts() async {
    final chosen = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          _ProductsSheet(products: _products, selected: _productIds),
    );
    if (chosen != null && mounted) setState(() => _productIds = chosen);
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
      _notice = null;
    });
    if (_name.text.trim().isEmpty || !_phoneValid) return;
    setState(() => _saving = true);
    final phone = widget.canEditPhone ? _phone.text : null;
    final before = _supplier;
    try {
      if (before == null) {
        await widget.remote.createSupplier(
          name: _name.text,
          phone: phone,
          productIds: _productIds.toList(),
        );
      } else {
        await widget.remote.updateSupplier(
          before.id,
          version: before.version,
          name: _name.text,
          phone: phone,
          productIds: _productIds.toList(),
        );
      }
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            before == null
                ? l10n.supplierFormCreated
                : l10n.supplierFormUpdated,
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error is ConflictApiException && before != null) {
        await _reload(before.id, l10n);
        return;
      }
      setState(() {
        _saving = false;
        _error = _message(error);
      });
    }
  }

  /// Version perimee : le fournisseur est relu, la personne verifie puis enregistre a nouveau.
  Future<void> _reload(String id, AppLocalizations l10n) async {
    try {
      final current = await widget.remote.supplier(id);
      if (!mounted) return;
      setState(() {
        _fill(current);
        _saving = false;
        _notice = l10n.supplierFormReloaded;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _message(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final chosen = [
      for (final product in _products)
        if (_productIds.contains(product.id)) product,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_supplier == null ? l10n.suppliersNew : l10n.suppliersEdit),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          if (_notice != null)
            Card(
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_notice!),
              ),
            ),
          TextField(
            controller: _name,
            maxLength: productNameMaxLength,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.supplierFormName,
              errorText: _submitted && _name.text.trim().isEmpty
                  ? l10n.supplierFormNameRequired
                  : null,
            ),
          ),
          if (widget.canEditPhone)
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.supplierFormPhone,
                helperText: l10n.supplierFormPhoneHelp,
                errorText: _submitted && !_phoneValid
                    ? l10n.supplierFormPhoneInvalid
                    : null,
              ),
            ),
          const SizedBox(height: 16),
          Text(l10n.supplierFormProducts, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final product in chosen)
                InputChip(
                  label: Text(
                    Formatters.isolateName(product.name(languageCode)),
                  ),
                  onDeleted: () => setState(
                    () => _productIds = {..._productIds}..remove(product.id),
                  ),
                ),
              ActionChip(
                avatar: const Icon(Icons.checklist, size: 18),
                label: Text(l10n.supplierFormChooseProducts),
                onPressed: _products.isEmpty ? null : _pickProducts,
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
            child: Text(
              _supplier == null
                  ? l10n.supplierFormCreate
                  : l10n.supplierFormSave,
            ),
          ),
        ],
      ),
    );
  }
}

/// Choix des produits fournis : recherche et cases a cocher, renvoie l'ensemble choisi.
class _ProductsSheet extends StatefulWidget {
  const _ProductsSheet({required this.products, required this.selected});

  final List<CatalogProduct> products;
  final Set<String> selected;

  @override
  State<_ProductsSheet> createState() => _ProductsSheetState();
}

class _ProductsSheetState extends State<_ProductsSheet> {
  final _search = TextEditingController();
  late final _chosen = {...widget.selected};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final query = _search.text.trim().toLowerCase();
    final visible = [
      for (final product in widget.products)
        if (query.isEmpty ||
            product.nameFr.toLowerCase().contains(query) ||
            (product.nameAr ?? '').contains(query))
          product,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.screenPadding,
            ),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.supplierFormSearchProducts,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: visible.length,
              itemBuilder: (context, index) {
                final product = visible[index];
                return CheckboxListTile(
                  key: ValueKey(product.id),
                  title: Text(
                    Formatters.isolateName(product.name(languageCode)),
                  ),
                  value: _chosen.contains(product.id),
                  onChanged: (value) => setState(
                    () => value ?? false
                        ? _chosen.add(product.id)
                        : _chosen.remove(product.id),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_chosen),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    AppSizes.primaryButtonHeight,
                  ),
                ),
                child: Text(l10n.supplierFormDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
