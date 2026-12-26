import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart' as api;
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:chantier_mobile/features/materials/domain/order_planning.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/to_order_screen.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Attente apres la derniere frappe d'un prix avant de redemander les montants au serveur.
const Duration orderPriceDebounce = Duration(milliseconds: 400);

/// Un bon deja cree pendant cette commande.
class CreatedPurchaseOrder {
  const CreatedPurchaseOrder({
    required this.id,
    required this.siteId,
    required this.number,
    required this.supplierName,
  });

  final String id;
  final String siteId;
  final String number;
  final String? supplierName;
}

/// Commande de demandes validees (1 a 50), **en ligne seulement** : un bon `BC-nnn` par chantier
/// et par fournisseur, tout ou rien. Le prix de la fiche produit est prerempli et peut etre change
/// pour cette commande (la fiche ne bouge pas) ; montants et total viennent du serveur (aucun
/// calcul ici). Prix et reference externe : seulement avec `Prices.View`. Renvoie les demandes
/// commandees. Memes regles que le back-office web (`GroupOrderModal`).
class OrderScreen extends StatefulWidget {
  const OrderScreen({
    required this.remote,
    required this.requests,
    required this.bySupplier,
    required this.withPrices,
    required this.onOpenPurchaseOrder,
    super.key,
  });

  final OrdersRemote remote;
  final List<api.MaterialRequestResponse> requests;

  /// « Repartir par fournisseur habituel » : chaque produit va chez son dernier fournisseur.
  final bool bySupplier;

  /// `Prices.View` : prix, montants et reference externe.
  final bool withPrices;
  final void Function(String siteId, String purchaseOrderId)
  onOpenPurchaseOrder;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _purchaseNumber = TextEditingController();
  final _note = TextEditingController();
  final _prices = <String, TextEditingController>{};
  final _sheetPrices = <String, ({double price, String unit})>{};
  final _clientIds = <String, String>{};
  final _excluded = <String>{};
  final _created = <CreatedPurchaseOrder>[];
  final _ordered = <String>[];
  Map<String, String> _refused = {};
  Timer? _debounce;

  late final DateTime _today = AlgeriaDate.today(DateTime.now());
  late DateTime _orderDate = _today;
  DateTime? _expectedDate;

  List<api.SupplierResponse> _suppliers = const [];
  List<api.LastSupplierResponse> _lastSuppliers = const [];
  String? _chosenSupplierId;
  api.OrderPreviewResponse? _preview;
  var _loading = true;
  var _previewing = false;
  var _pricesPending = false;
  var _sending = false;
  var _submitted = false;
  ApiException? _loadError;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _purchaseNumber.dispose();
    _note.dispose();
    for (final controller in _prices.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<api.MaterialRequestResponse> get _lines => [
    for (final request in widget.requests)
      if (!_excluded.contains(request.id)) request,
  ];

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final productIds = {
        for (final request in widget.requests)
          if (request.product.productId != null) request.product.productId!,
      }.toList();
      final results = await Future.wait([
        widget.remote.suppliers(),
        widget.remote.lastSuppliers(productIds),
      ]);
      if (!mounted) return;
      setState(() {
        _suppliers = results[0] as List<api.SupplierResponse>;
        _lastSuppliers = results[1] as List<api.LastSupplierResponse>;
        _loading = false;
      });
      await _refreshPreview();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  /// Prix saisi (different de la fiche) d'une ligne, `null` : on garde le prix de la fiche.
  double? _typedPrice(String requestId) {
    final controller = _prices[requestId];
    if (controller == null || !widget.withPrices) return null;
    final typed = parseOrderPrice(controller.text);
    final sheet = _sheetPrices[requestId]?.price;
    return typed != null && typed != sheet ? typed : null;
  }

  Future<void> _refreshPreview() async {
    final lines = _lines;
    if (lines.isEmpty) return;
    setState(() => _previewing = true);
    try {
      final preview = await widget.remote.preview({
        for (final request in lines) request.id: _typedPrice(request.id),
      });
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _previewing = false;
        _pricesPending = false;
        for (final line in preview.lines) {
          final commercial = line.commercial;
          if (commercial == null) continue;
          _sheetPrices[line.requestId] = (
            price: commercial.productUnitPrice,
            unit: commercial.priceUnit.json ?? '',
          );
          _prices.putIfAbsent(
            line.requestId,
            () => TextEditingController(
              text: orderPriceText(commercial.productUnitPrice),
            ),
          );
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _previewing = false;
        _pricesPending = false;
        _preview = null;
        _error = _message(error);
      });
    }
  }

  void _priceChanged() {
    setState(() {
      _pricesPending = true;
      _refused = {};
    });
    _debounce?.cancel();
    _debounce = Timer(orderPriceDebounce, _refreshPreview);
  }

  String _message(ApiException error) {
    final l10n = AppLocalizations.of(context);
    return error is NetworkApiException || error is TimeoutApiException
        ? l10n.orderNeedsNetwork
        : apiErrorMessage(l10n, error);
  }

  // ------------------------------------------------------------ regles de fournisseur

  List<String> get _productIds => {
    for (final request in _lines)
      if (request.product.productId != null) request.product.productId!,
  }.toList();

  String? get _lastUsed =>
      widget.bySupplier ? null : commonSupplierId(_productIds, _lastSuppliers);

  String get _supplierId => _chosenSupplierId ?? _lastUsed ?? '';

  String? _habitualOf(api.MaterialRequestResponse request) => _lastSuppliers
      .where((last) => last.productId == request.product.productId)
      .map((last) => last.supplierId)
      .firstOrNull;

  String _supplierOf(api.MaterialRequestResponse request) =>
      widget.bySupplier ? (_habitualOf(request) ?? _supplierId) : _supplierId;

  bool get _needsSupplier =>
      !widget.bySupplier ||
      _lines.any((request) => _habitualOf(request) == null);

  String _supplierName(String supplierId) =>
      _suppliers.where((s) => s.id == supplierId).firstOrNull?.name ?? '…';

  List<OrderGroup> get _groups => planOrders(_lines, _supplierOf);

  // ------------------------------------------------------------ motifs par ligne

  api.OrderPreviewLineResponse? _previewOf(String requestId) =>
      _preview?.lines.where((line) => line.requestId == requestId).firstOrNull;

  String? _problemOf(String requestId) {
    final refusal = _refused[requestId];
    return _previewOf(requestId)?.blocker ??
        (refusal != null && !fixableOrderBlockers.contains(refusal)
            ? refusal
            : null);
  }

  bool get _ready =>
      _preview != null &&
      !_previewing &&
      !_pricesPending &&
      _lines.isNotEmpty &&
      _lines.every((request) => _problemOf(request.id) == null) &&
      (!_needsSupplier || _supplierId.isNotEmpty);

  // ------------------------------------------------------------ envoi

  bool get _datesInvalid =>
      _expectedDate != null && _expectedDate!.isBefore(_orderDate);

  Future<void> _submit() async {
    if (_sending || !_ready) return;
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (_datesInvalid || _note.text.length > orderNoteMaxLength) return;
    final groups = _groups;
    setState(() {
      _sending = true;
      _refused = {};
    });
    var refusals = <String, String>{};
    String? failure;
    for (final group in groups) {
      final clientId = _clientIds.putIfAbsent(group.key, generateClientId);
      try {
        final order = await widget.remote.createPurchaseOrder(
          group.siteId,
          clientId: clientId,
          supplierId: group.supplierId,
          orderDate: _orderDate,
          expectedDeliveryDate: _expectedDate,
          // La reference externe vaut pour un bon : jamais repetee sur plusieurs fournisseurs.
          purchaseOrderNumber: widget.withPrices && !widget.bySupplier
              ? _purchaseNumber.text
              : null,
          note: _note.text,
          lines: [
            for (final request in group.requests)
              PurchaseOrderLineInput(
                requestId: request.id,
                expectedAmount: _previewOf(request.id)?.commercial?.amount,
                unitPrice: _typedPrice(request.id),
              ),
          ],
        );
        if (!mounted) return;
        setState(() {
          _created.add(
            CreatedPurchaseOrder(
              id: order.id,
              siteId: group.siteId,
              number: order.number,
              supplierName: order.supplierName,
            ),
          );
          final ids = group.requests.map((r) => r.id).toList();
          _ordered.addAll(ids);
          _excluded.addAll(ids);
        });
      } on ApiException catch (error) {
        final lines = refusedLines(error, group.requests.map((r) => r.id));
        if (lines.isNotEmpty) {
          refusals = {...refusals, ...lines};
        } else {
          // Refus commun (fournisseur, date, reseau) : inutile d'essayer les autres bons.
          failure = _message(error);
          break;
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = failure;
      _refused = refusals;
    });
    if (refusals.isNotEmpty) await _refreshPreview();
  }

  void _removeRefused() {
    setState(() {
      _excluded.addAll([
        for (final request in _lines)
          if (_problemOf(request.id) != null &&
              !fixableOrderBlockers.contains(_problemOf(request.id)))
            request.id,
      ]);
      _refused = {};
    });
    unawaited(_refreshPreview());
  }

  Future<void> _pickDate({required bool expected}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: expected ? (_expectedDate ?? _orderDate) : _orderDate,
      firstDate: expected ? _orderDate : DateTime(_today.year - 1),
      lastDate: expected ? DateTime(_today.year + 2) : _today,
    );
    if (picked == null) return;
    setState(() {
      if (expected) {
        _expectedDate = picked;
      } else {
        _orderDate = picked;
      }
    });
  }

  // ------------------------------------------------------------ affichage

  String _supplierLabel(api.SupplierResponse supplier) => supplier.name;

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

  Widget _lineCard(AppLocalizations l10n, api.MaterialRequestResponse request) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final code = _problemOf(request.id);
    final commercial = _previewOf(request.id)?.commercial;
    final controller = _prices[request.id];
    final sheet = _sheetPrices[request.id];
    final typedText = controller?.text ?? '';
    final invalid = controller != null && parseOrderPrice(typedText) == null;
    // Un montant n'est montre que s'il correspond au prix affiche : jamais celui d'avant la saisie.
    final upToDate =
        commercial != null && !_pricesPending && !_previewing && !invalid;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              orderProductName(l10n, request.product, arabic),
              style: theme.textTheme.titleMedium,
            ),
            Text(
              '${orderQuantityText(l10n, request.quantity)} · '
              '${Formatters.isolateLtr('${request.siteCode ?? ''} ${request.number}')}',
            ),
            if (widget.bySupplier)
              Text(
                _supplierOf(request).isEmpty
                    ? l10n.orderToChoose
                    : Formatters.isolateName(
                        _supplierName(_supplierOf(request)),
                      ),
              ),
            if (widget.withPrices && sheet != null && controller != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.orderPriceLabel(
                      unitLabel(l10n, sheet.unit),
                    ),
                    suffixText: 'DZD',
                    errorText: invalid ? l10n.orderPriceInvalid : null,
                  ),
                  onChanged: (_) => _priceChanged(),
                ),
              ),
            if (upToDate)
              Text(
                l10n.orderLineAmount(cashMoneyText(commercial.amount)),
                style: theme.textTheme.titleSmall,
              ),
            if (code != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  apiErrorMessage(l10n, _codeError(code)),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Message d'un code de refus de ligne (ex. `PRIX_PRODUIT_MANQUANT`).
  ApiException _codeError(String code) =>
      BusinessRuleApiException(status: 422, code: code);

  Widget _form(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final lines = _lines;
    final groups = _groups;
    final late = _expectedDate == null
        ? const <api.MaterialRequestResponse>[]
        : [
            for (final request in lines)
              if (_expectedDate!.isAfter(request.neededBy)) request,
          ];
    final totals = _preview?.commercial;
    final refusedCount = lines
        .where(
          (r) =>
              _problemOf(r.id) != null &&
              !fixableOrderBlockers.contains(_problemOf(r.id)),
        )
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.orderIntro),
        if (refusedCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(
              onPressed: _removeRefused,
              child: Text(l10n.orderRemoveRefused),
            ),
          ),
        if (_needsSupplier)
          _section(
            widget.bySupplier ? l10n.orderSupplierFallback : l10n.orderSupplier,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OptionChips<api.SupplierResponse>(
                  options: _suppliers,
                  selected: _suppliers
                      .where((s) => s.id == _supplierId)
                      .firstOrNull,
                  searchText: _supplierLabel,
                  labelBuilder: (context, supplier, style) =>
                      Text(Formatters.isolateName(supplier.name), style: style),
                  onSelected: (supplier) =>
                      setState(() => _chosenSupplierId = supplier.id),
                ),
                if (_submitted && _supplierId.isEmpty)
                  Text(
                    l10n.orderSupplierRequired,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                if (_chosenSupplierId == null && _lastUsed != null)
                  Text(
                    l10n.orderSupplierLast,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        _section(
          l10n.orderDate,
          OutlinedButton.icon(
            onPressed: () => _pickDate(expected: false),
            icon: const Icon(Icons.event_outlined),
            label: Text(Formatters.isolateLtr(Formatters.date(_orderDate))),
          ),
        ),
        _section(
          l10n.orderExpectedDate,
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(expected: true),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: Text(
                    _expectedDate == null
                        ? l10n.orderNoDate
                        : Formatters.isolateLtr(
                            Formatters.date(_expectedDate!),
                          ),
                  ),
                ),
              ),
              if (_expectedDate != null)
                IconButton(
                  onPressed: () => setState(() => _expectedDate = null),
                  icon: const Icon(Icons.close),
                  tooltip: l10n.orderNoDate,
                ),
            ],
          ),
        ),
        if (_submitted && _datesInvalid)
          Text(
            l10n.orderExpectedBeforeOrder,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        if (late.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.orderLate(late.map((r) => r.number).join(', ')),
              style: theme.textTheme.bodySmall,
            ),
          ),
        if (widget.withPrices && !widget.bySupplier)
          _section(
            l10n.orderPurchaseNumber,
            TextField(
              controller: _purchaseNumber,
              maxLength: purchaseOrderNumberMaxLength,
              textDirection: TextDirection.ltr,
            ),
          ),
        const SizedBox(height: 16),
        for (final request in lines) _lineCard(l10n, request),
        _section(
          l10n.orderNote,
          TextField(
            controller: _note,
            maxLength: orderNoteMaxLength,
            maxLines: 2,
          ),
        ),
        if (widget.withPrices && totals != null && !_pricesPending)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.orderTotal(cashMoneyText(totals.total)),
              style: theme.textTheme.titleLarge,
            ),
          ),
        if (widget.withPrices && (totals?.unpricedLineCount ?? 0) > 0)
          Text(l10n.orderMissingPrices(totals!.unpricedLineCount.toString())),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _ready && !_sending ? _submit : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
          ),
          child: _sending || _previewing
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              : Text(
                  widget.bySupplier
                      ? l10n.orderSplitConfirm(groups.length.toString())
                      : l10n.orderConfirm(lines.length.toString()),
                ),
        ),
      ],
    );
  }

  Widget _createdList(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(l10n.orderDoneTitle, style: Theme.of(context).textTheme.titleMedium),
      for (final order in _created)
        Card(
          child: ListTile(
            title: Text(Formatters.isolateLtr(order.number)),
            subtitle: order.supplierName == null
                ? null
                : Text(Formatters.isolateName(order.supplierName!)),
            trailing: TextButton(
              onPressed: () =>
                  widget.onOpenPurchaseOrder(order.siteId, order.id),
              child: Text(l10n.orderOpenPurchaseOrder),
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final finished = _created.isNotEmpty && _lines.isEmpty;
    final Widget body;
    if (_loading) {
      body = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_loadError != null) {
      body = CashLoadError(error: _loadError!, onRetry: _init);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_created.isNotEmpty) _createdList(l10n),
          if (!finished) ...[
            if (_created.isNotEmpty) const SizedBox(height: 16),
            _form(l10n),
          ],
        ],
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(List<String>.of(_ordered));
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.bySupplier ? l10n.orderSplitTitle : l10n.orderTitle,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: body,
          ),
        ),
      ),
    );
  }
}
