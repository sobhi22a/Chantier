import 'dart:async';

import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/catalog/data/catalog_remote.dart';
import 'package:chantier_mobile/features/catalog/domain/catalog_product.dart';
import 'package:chantier_mobile/features/materials/domain/order_planning.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Creation et modification d'un produit (avec `version`), **en ligne** : nom, categorie, unites
/// autorisees, unite par defaut, masse du sac et un prix par groupe d'unites convertibles. Changer
/// la masse du sac se confirme (CA-MAT-015.3). Renvoie `true` (via `pop`) une fois enregistre.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({required this.remote, this.product, super.key});

  final CatalogRemote remote;

  /// Produit a modifier ; absent pour une creation.
  final CatalogProduct? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _nameFr = TextEditingController();
  final _nameAr = TextEditingController();
  final _bagMass = TextEditingController();
  final _prices = <String, TextEditingController>{};

  CatalogProduct? _product;
  List<String> _activeUnits = measureUnitCodes;
  String _category = 'Other';
  List<String> _allowed = const [];
  String _default = '';
  var _submitted = false;
  var _saving = false;
  String? _error;
  String? _notice;

  bool get _isCreation => _product == null;

  @override
  void initState() {
    super.initState();
    _fill(widget.product);
    unawaited(_loadUnits());
  }

  @override
  void dispose() {
    _nameFr.dispose();
    _nameAr.dispose();
    _bagMass.dispose();
    for (final controller in _prices.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _fill(CatalogProduct? product) {
    _product = product;
    if (product == null) return;
    _nameFr.text = product.nameFr;
    _nameAr.text = product.nameAr ?? '';
    _category = product.category;
    _allowed = [...product.allowedUnits];
    _default = product.defaultUnit;
    _bagMass.text = product.bagMassKg == null ? '' : _plain(product.bagMassKg!);
    for (final entry in product.unitPrices.entries) {
      _price(entry.key).text = orderPriceText(entry.value);
    }
  }

  static String _plain(double value) =>
      (value == value.roundToDouble()
              ? value.toInt().toString()
              : value.toString())
          .replaceAll('.', ',');

  TextEditingController _price(String unit) =>
      _prices.putIfAbsent(unit, TextEditingController.new);

  /// Unites actives du serveur ; sans reponse, toutes celles du contrat (le serveur juge).
  Future<void> _loadUnits() async {
    try {
      final codes = await widget.remote.activeUnitCodes();
      if (mounted) setState(() => _activeUnits = codes);
    } on ApiException {
      // Liste complete gardee.
    }
  }

  List<String> get _pricedUnits => priceUnits(_allowed, _default, [
    for (final entry in _prices.entries)
      if (entry.value.text.trim().isNotEmpty) entry.key,
  ]);

  void _toggleUnit(String unit, bool selected) => setState(() {
    _allowed = selected
        ? [
            for (final code in measureUnitCodes)
              if (code == unit || _allowed.contains(code)) code,
          ]
        : [
            for (final code in _allowed)
              if (code != unit) code,
          ];
    if (!_allowed.contains(_default)) {
      _default = _allowed.isEmpty ? '' : _allowed.first;
    }
  });

  String? _priceError(AppLocalizations l10n, String unit) {
    if (!_submitted) return null;
    final text = _price(unit).text;
    if (text.trim().isEmpty) return l10n.productFormPriceRequired;
    return parseOrderPrice(text) == null ? l10n.productFormPriceInvalid : null;
  }

  bool get _valid =>
      _nameFr.text.trim().isNotEmpty &&
      _allowed.isNotEmpty &&
      _default.isNotEmpty &&
      (!_allowed.contains('sac') || parseBagMass(_bagMass.text) != null) &&
      _pricedUnits.every((unit) => parseOrderPrice(_price(unit).text) != null);

  Future<bool> _confirmMass(AppLocalizations l10n, double? mass) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.productFormBagMassChangeTitle),
          content: Text(
            l10n.productFormBagMassChangeMessage(
              mass == null ? '—' : _plain(mass),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.productFormBagMassChangeConfirm),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
      _notice = null;
    });
    if (!_valid) return;
    final mass = _allowed.contains('sac') ? parseBagMass(_bagMass.text) : null;
    final before = _product;
    if (before != null &&
        before.bagMassKg != null &&
        mass != before.bagMassKg &&
        !await _confirmMass(l10n, mass)) {
      return;
    }
    if (!mounted) return;
    final input = ProductInput(
      nameFr: _nameFr.text,
      nameAr: _nameAr.text,
      category: _category,
      allowedUnits: _allowed,
      defaultUnit: _default,
      bagMassKg: mass,
      unitPrices: {
        for (final unit in _pricedUnits)
          unit: parseOrderPrice(_price(unit).text)!,
      },
    );
    setState(() => _saving = true);
    try {
      if (before == null) {
        await widget.remote.createProduct(input);
      } else {
        await widget.remote.updateProduct(
          before.id,
          input,
          version: before.version,
        );
      }
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            before == null ? l10n.productFormCreated : l10n.productFormUpdated,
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
        _error = _message(error, l10n);
      });
    }
  }

  /// Version perimee : le produit est relu, la personne verifie puis enregistre a nouveau.
  Future<void> _reload(String id, AppLocalizations l10n) async {
    try {
      final current = await widget.remote.product(id);
      if (!mounted) return;
      setState(() {
        for (final controller in _prices.values) {
          controller.clear();
        }
        _fill(current);
        _saving = false;
        _notice = l10n.productFormReloaded;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _message(error, l10n);
      });
    }
  }

  String _message(ApiException error, AppLocalizations l10n) =>
      error is NetworkApiException || error is TimeoutApiException
      ? l10n.catalogOnline
      : apiErrorMessage(l10n, error);

  Widget _section(String label, Widget child) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );

  Widget _errorText(String text) =>
      Text(text, style: TextStyle(color: Theme.of(context).colorScheme.error));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selectable = [
      for (final code in measureUnitCodes)
        if (_activeUnits.contains(code) || _allowed.contains(code)) code,
    ];
    final priced = _pricedUnits;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isCreation ? l10n.productFormCreateTitle : l10n.productsEdit,
        ),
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
            controller: _nameFr,
            maxLength: productNameMaxLength,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.productFormNameFr,
              errorText: _submitted && _nameFr.text.trim().isEmpty
                  ? l10n.productFormNameRequired
                  : null,
            ),
          ),
          TextField(
            controller: _nameAr,
            maxLength: productNameMaxLength,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              labelText: l10n.productFormNameAr,
              helperText: l10n.productFormNameArHelp,
            ),
          ),
          _section(
            l10n.productFormCategory,
            Wrap(
              spacing: 8,
              children: [
                for (final category in productCategories)
                  ChoiceChip(
                    label: Text(productCategoryLabel(l10n, category)),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
          ),
          _section(
            l10n.productFormUnits,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final unit in selectable)
                      FilterChip(
                        key: ValueKey('unit-$unit'),
                        label: Text(unitLabel(l10n, unit)),
                        selected: _allowed.contains(unit),
                        onSelected: (selected) => _toggleUnit(unit, selected),
                      ),
                  ],
                ),
                if (_submitted && _allowed.isEmpty)
                  _errorText(l10n.productFormUnitsRequired),
              ],
            ),
          ),
          if (_allowed.isNotEmpty)
            _section(
              l10n.productFormDefaultUnit,
              Wrap(
                spacing: 8,
                children: [
                  for (final unit in _allowed)
                    ChoiceChip(
                      key: ValueKey('default-$unit'),
                      label: Text(unitLabel(l10n, unit)),
                      selected: _default == unit,
                      onSelected: (_) => setState(() => _default = unit),
                    ),
                ],
              ),
            ),
          if (_allowed.contains('sac'))
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: TextField(
                controller: _bagMass,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textDirection: TextDirection.ltr,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.productFormBagMass,
                  helperText: l10n.productFormBagMassHelp,
                  helperMaxLines: 2,
                  suffixText: 'kg',
                  errorText: _submitted && parseBagMass(_bagMass.text) == null
                      ? l10n.productFormBagMassInvalid
                      : null,
                ),
              ),
            ),
          if (priced.isNotEmpty)
            _section(
              l10n.productFormPrices,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final unit in priced)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        key: ValueKey('price-$unit'),
                        controller: _price(unit),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        textDirection: TextDirection.ltr,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: l10n.productFormPriceFor(
                            unitLabel(l10n, unit),
                          ),
                          helperText: _converted(l10n, unit),
                          helperMaxLines: 2,
                          suffixText: 'DZD',
                          errorText: _priceError(l10n, unit),
                        ),
                      ),
                    ),
                  Text(
                    l10n.productFormPricesHelp,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          if (_submitted && _default.isEmpty && _allowed.isNotEmpty)
            _errorText(l10n.productFormDefaultRequired),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _errorText(_error!),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
            child: _saving
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    _isCreation ? l10n.productFormCreate : l10n.productFormSave,
                  ),
          ),
        ],
      ),
    );
  }

  /// Unites couvertes par ce prix (masse du sac), dites sous le champ.
  String? _converted(AppLocalizations l10n, String unit) {
    if (!isMassUnit(unit)) return null;
    final others = [
      for (final other in _allowed)
        if (other != unit && isMassUnit(other)) unitLabel(l10n, other),
    ];
    return others.isEmpty
        ? null
        : l10n.productFormPriceConverted(others.join(', '));
  }
}
