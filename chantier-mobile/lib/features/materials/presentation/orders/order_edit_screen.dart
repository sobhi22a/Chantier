import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart' as api;
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:chantier_mobile/features/materials/domain/order_planning.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Modification de la commande d'une demande (CA-MAT-005), en ligne : la commande, sa `version` et
/// son prix sont lus sur le serveur. Seuls les champs changes sont envoyes ; une valeur deja
/// posee se remplace, elle ne s'efface pas. Prix et n° de bon externe : avec `Prices.View`.
/// Renvoie `true` (via `pop`) quand la commande a ete modifiee.
class OrderEditScreen extends StatefulWidget {
  const OrderEditScreen({
    required this.remote,
    required this.siteId,
    required this.requestId,
    required this.withPrices,
    super.key,
  });

  final OrdersRemote remote;
  final String siteId;
  final String requestId;
  final bool withPrices;

  @override
  State<OrderEditScreen> createState() => _OrderEditScreenState();
}

class _OrderEditScreenState extends State<OrderEditScreen> {
  final _purchaseNumber = TextEditingController();
  final _note = TextEditingController();
  final _price = TextEditingController();

  late final DateTime _today = AlgeriaDate.today(DateTime.now());
  api.MaterialRequestDetailResponse? _request;
  List<api.SupplierResponse> _suppliers = const [];
  String? _supplierId;
  DateTime? _expectedDate;
  ApiException? _loadError;
  String? _error;
  var _loading = true;
  var _saving = false;

  api.OrderResponse? get _order => _request?.order;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _purchaseNumber.dispose();
    _note.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.remote.requestDetail(widget.siteId, widget.requestId),
        widget.remote.suppliers(),
      ]);
      if (!mounted) return;
      final request = results[0] as api.MaterialRequestDetailResponse;
      final order = request.order;
      setState(() {
        _request = request;
        _suppliers = results[1] as List<api.SupplierResponse>;
        _supplierId = order?.supplierId;
        _expectedDate = order?.expectedDeliveryDate;
        _note.text = order?.note ?? '';
        _purchaseNumber.text = order?.commercial?.purchaseOrderNumber ?? '';
        _price.text = orderPriceText(order?.commercial?.unitPrice);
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

  Future<void> _pickDate() async {
    final order = _order;
    if (order == null) return;
    final first = DateTime(
      order.orderDate.year,
      order.orderDate.month,
      order.orderDate.day,
    );
    final current = _expectedDate ?? _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(first) ? first : current,
      firstDate: first,
      lastDate: DateTime(_today.year + 2),
    );
    if (picked != null) setState(() => _expectedDate = picked);
  }

  bool _sameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  Future<void> _save() async {
    final order = _order;
    final l10n = AppLocalizations.of(context);
    if (order == null || _saving) return;
    final typedPrice = widget.withPrices ? parseOrderPrice(_price.text) : null;
    final sheetPrice = order.commercial?.unitPrice;
    final supplier = _supplierId != order.supplierId ? _supplierId : null;
    final expected = _sameDay(_expectedDate, order.expectedDeliveryDate)
        ? null
        : _expectedDate;
    final price = typedPrice != null && typedPrice != sheetPrice
        ? typedPrice
        : null;
    final number =
        widget.withPrices &&
            _purchaseNumber.text.trim() !=
                (order.commercial?.purchaseOrderNumber ?? '')
        ? _purchaseNumber.text
        : null;
    final note = _note.text.trim() != (order.note ?? '') ? _note.text : null;
    if (supplier == null &&
        expected == null &&
        price == null &&
        number == null &&
        note == null) {
      setState(() => _error = l10n.orderEditNothing);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.remote.updateOrder(
        widget.siteId,
        widget.requestId,
        version: order.version,
        supplierId: supplier,
        expectedDeliveryDate: expected,
        unitPrice: price,
        purchaseOrderNumber: number,
        note: note,
      );
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.orderEditDone)));
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      final conflict = error is ConflictApiException;
      setState(() {
        _saving = false;
        _error = _message(error);
      });
      // Version perimee : on relit la commande, sans perdre le message.
      if (conflict) {
        final message = _error;
        await _load();
        if (mounted) setState(() => _error = message);
      }
    }
  }

  String _message(ApiException error) {
    final l10n = AppLocalizations.of(context);
    return error is NetworkApiException || error is TimeoutApiException
        ? l10n.orderEditOnline
        : apiErrorMessage(l10n, error);
  }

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

  Widget _form(AppLocalizations l10n, api.OrderResponse order) {
    final theme = Theme.of(context);
    final unit = order.commercial?.priceUnit;
    return ListView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      children: [
        _section(
          l10n.orderSupplier,
          OptionChips<api.SupplierResponse>(
            options: _suppliers,
            selected: _suppliers.where((s) => s.id == _supplierId).firstOrNull,
            searchText: (supplier) => supplier.name,
            labelBuilder: (context, supplier, style) =>
                Text(Formatters.isolateName(supplier.name), style: style),
            onSelected: (supplier) => setState(() => _supplierId = supplier.id),
          ),
        ),
        _section(
          l10n.orderExpectedDate,
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.local_shipping_outlined),
            label: Text(
              _expectedDate == null
                  ? l10n.orderNoDate
                  : Formatters.isolateLtr(Formatters.date(_expectedDate!)),
            ),
          ),
        ),
        if (widget.withPrices && order.commercial != null) ...[
          _section(
            l10n.orderPriceLabel(
              unit?.json == null ? '' : unitLabel(l10n, unit!.json!),
            ),
            TextField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(suffixText: 'DZD'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.orderEditPriceHint,
              style: theme.textTheme.bodySmall,
            ),
          ),
          _section(
            l10n.orderPurchaseNumber,
            TextField(
              controller: _purchaseNumber,
              maxLength: purchaseOrderNumberMaxLength,
              textDirection: TextDirection.ltr,
            ),
          ),
        ],
        _section(
          l10n.orderNote,
          TextField(
            controller: _note,
            maxLength: orderNoteMaxLength,
            maxLines: 2,
          ),
        ),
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
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
          ),
          child: _saving
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.orderEditSave),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = _order;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.orderEditTitle(
            Formatters.isolateLtr(
              order?.number ?? _request?.number ?? l10n.orderEditAction,
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null || order == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _loadError == null
                          ? l10n.orderEditOnline
                          : _message(_loadError!),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: Text(l10n.actionRetry),
                    ),
                  ],
                ),
              ),
            )
          : _form(l10n, order),
    );
  }
}
