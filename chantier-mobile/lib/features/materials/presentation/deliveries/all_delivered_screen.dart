import 'dart:async';

import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/l10n/quantity_format.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/theme/terrain_styles.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/materials/data/deliveries_repository.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:chantier_mobile/features/materials/domain/delivery_form_rules.dart';
import 'package:chantier_mobile/features/materials/domain/delivery_operations.dart';
import 'package:chantier_mobile/features/materials/domain/order_info.dart';
import 'package:chantier_mobile/features/materials/domain/purchase_order_listing.dart';
import 'package:chantier_mobile/features/materials/domain/quantity.dart';
import 'package:chantier_mobile/features/materials/domain/request_form_rules.dart';
import 'package:chantier_mobile/features/materials/domain/request_listing.dart';
import 'package:chantier_mobile/features/materials/domain/request_operations.dart';
import 'package:chantier_mobile/features/materials/domain/request_overlay.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/reception_prompt.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// « Tout livre » depuis un bon de commande (ADR 0021), **hors ligne** : une ligne par demande du
/// bon, cochee, avec le reste a livrer et son unite. On corrige les ecarts, on decoche ce qui n'est
/// pas arrive, puis « Enregistrer » ecrit une livraison par ligne (memes operations qu'une saisie
/// ligne par ligne). Toutes sont conformes : une reserve se saisit commande par commande.
class AllDeliveredScreen extends StatefulWidget {
  const AllDeliveredScreen({
    required this.siteId,
    required this.user,
    required this.lines,
    required this.deliveries,
    required this.materials,
    DateTime Function()? now,
    super.key,
  }) : _now = now;

  final String siteId;
  final AuthUser user;

  /// Lignes du bon a livrer, figees a l'ouverture (au moins une).
  final List<RequestView> lines;
  final DeliveriesRepository deliveries;
  final MaterialsRepository materials;
  final DateTime Function()? _now;

  @override
  State<AllDeliveredScreen> createState() => _AllDeliveredScreenState();
}

class _Line {
  _Line(this.view, Quantity remaining)
    : unit = remaining.unit,
      quantity = TextEditingController(
        text: remaining.value.toString().replaceAll('.', ','),
      );

  final RequestView view;
  final MeasureUnit unit;
  final TextEditingController quantity;

  /// Cree a l'ouverture, jamais a l'envoi (anti-doublon).
  final String clientId = generateClientId();
  bool delivered = true;

  ({Quantity? quantity, String? error}) get checked =>
      RequestFormRules.checkQuantity(quantity.text, unit);
}

class _AllDeliveredScreenState extends State<AllDeliveredScreen> {
  late final List<_Line> _lines = [
    for (final view in widget.lines)
      if (quantityToDeliver(view) case final Quantity remaining)
        _Line(view, remaining),
  ];
  final _note = TextEditingController();
  late DateTime _date = _today;
  bool _saving = false;

  DateTime get _today =>
      AlgeriaDate.today((widget._now ?? DateTime.now)().toUtc());

  List<_Line> get _chosen => [
    for (final line in _lines)
      if (line.delivered) line,
  ];

  bool get _canSubmit =>
      !_saving &&
      _chosen.isNotEmpty &&
      _chosen.every((line) => line.checked.quantity != null);

  @override
  void dispose() {
    for (final line in _lines) {
      line.quantity.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.utc(today.year - 1, today.month, today.day),
      // Jamais dans le futur (CA-MAT-006.5).
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime.utc(picked.year, picked.month, picked.day));
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final chosen = _chosen;
    // Bouton inactif des l'appui : un second appui ne part pas.
    setState(() => _saving = true);

    for (final line in chosen) {
      final quantity = line.checked.quantity!;
      final order = line.view.row.order;
      await widget.deliveries.record(
        clientId: line.clientId,
        siteId: widget.siteId,
        userId: widget.user.id,
        recorderName: widget.user.fullName,
        draft: DeliveryDraft(
          request: RequestRef.of(line.view.stored),
          supplierId: order?.supplierId,
          freeSupplierName: order?.supplierId == null
              ? order?.supplierName
              : null,
          quantity: quantity,
          deliveryDate: _date,
          deliveryNoteNumber: DeliveryFormRules.normalizeNoteNumber(_note.text),
        ),
        label: [
          requestProductName(line.view.row, languageCode),
          formatQuantity(l10n, quantity),
        ].join(' · '),
        photoLabel: l10n.pendingEntityPhoto,
        maxPhotos: 0,
        request: line.view.stored,
        quantityInRequest: quantity,
      );
    }
    if (!mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.allDeliveredSaved(chosen.length))),
    );
    // Une question par demande devenue « Livree » : la reception n'est jamais automatique.
    if (widget.user.canReceiveRequests) {
      for (final line in chosen) {
        await offerReception(
          context: context,
          materials: widget.materials,
          userId: widget.user.id,
          requestId: line.view.id,
        );
        if (!mounted) return;
      }
    }
    Navigator.of(context).pop(true);
  }

  Widget _lineCard(AppLocalizations l10n, _Line line) {
    final theme = Theme.of(context);
    final row = line.view.row;
    final languageCode = Localizations.localeOf(context).languageCode;
    final error = line.checked.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Toute la rangee se touche : gants, plein soleil.
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: line.delivered,
              onChanged: (value) =>
                  setState(() => line.delivered = value ?? false),
              title: Text(
                Formatters.isolateName(requestProductName(row, languageCode)),
                style: theme.textTheme.titleMedium,
              ),
              subtitle: row.number == null ? null : LtrText(row.number!),
            ),
            if (line.delivered)
              TextField(
                key: ValueKey('quantity-${line.view.id}'),
                controller: line.quantity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                textDirection: TextDirection.ltr,
                // Le nombre reste au debut de la lecture, l'unite a la fin : en arabe, sans cela,
                // les deux se collent a gauche.
                textAlign: Directionality.of(context) == TextDirection.rtl
                    ? TextAlign.right
                    : TextAlign.left,
                style: context.keyValueStyle,
                decoration: InputDecoration(
                  labelText: l10n.deliveryFormQuantity,
                  suffixText: unitLabel(l10n, line.unit.code),
                  errorText: error == null
                      ? null
                      : errorMessageForCode(l10n, error),
                ),
                onChanged: (_) => setState(() {}),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final order = widget.lines.first.row.order;
    final yesterday = DateTime.utc(_today.year, _today.month, _today.day - 1);
    final otherDay = _date != _today && _date != yesterday;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.allDeliveredTitle(Formatters.isolateLtr(order?.number ?? '—')),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (order?.supplierName != null)
                      Text(
                        Formatters.isolateName(order!.supplierName!),
                        style: theme.textTheme.titleLarge,
                      ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.allDeliveredIntro,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    for (final line in _lines) ...[
                      _lineCard(l10n, line),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      l10n.deliveryFormDate,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OptionChip(
                          selected: _date == _today,
                          onSelected: () => setState(() => _date = _today),
                          child: (style) =>
                              Text(l10n.deliveryFormToday, style: style),
                        ),
                        OptionChip(
                          selected: _date == yesterday,
                          onSelected: () => setState(() => _date = yesterday),
                          child: (style) =>
                              Text(l10n.deliveryFormYesterday, style: style),
                        ),
                        OptionChip(
                          selected: otherDay,
                          onSelected: _pickDate,
                          child: (style) => Text(
                            otherDay
                                ? Formatters.isolateLtr(Formatters.date(_date))
                                : l10n.deliveryFormOtherDate,
                            style: style,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _note,
                      maxLength: DeliveryFormRules.noteNumberMaxLength,
                      textCapitalization: TextCapitalization.characters,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: l10n.deliveryFormNote,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _canSubmit ? _submit : null,
                  child: Text(l10n.allDeliveredSave(_chosen.length)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
