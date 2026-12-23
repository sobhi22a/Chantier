import 'dart:async';

import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_rules.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const List<String> _paymentModes = ['Cash', 'Cheque', 'BankTransfer'];

/// Parametres de navigation du formulaire (`extra` de la route) : valeurs preremplies
/// (« A verifier »), saisie remplacee.
class CashReturnFormArgs {
  const CashReturnFormArgs({this.initial, this.replacing});

  final CashReturnDraft? initial;
  final OutboxRow? replacing;
}

/// « Nouvelle restitution » (le titulaire rend de l'argent a la caisse, ADR 0023, 0026), hors
/// ligne. Le `clientId` est cree a l'ouverture ; le bouton est inactif des l'appui.
class CashReturnFormScreen extends StatefulWidget {
  const CashReturnFormScreen({
    required this.cashBoxId,
    required this.siteId,
    required this.userId,
    required this.repository,
    this.initial,
    this.replacing,
    super.key,
  });

  final String cashBoxId;
  final String siteId;
  final String userId;
  final CashRepository repository;

  /// « A verifier » : saisie refusee a corriger, preremplie ; une nouvelle creation remplace
  /// [replacing].
  final CashReturnDraft? initial;
  final OutboxRow? replacing;

  @override
  State<CashReturnFormScreen> createState() => _CashReturnFormScreenState();
}

class _CashReturnFormScreenState extends State<CashReturnFormScreen> {
  final String _clientId = generateClientId();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _noteController = TextEditingController();

  bool _saving = false;
  DateTime _date = AlgeriaDate.today(DateTime.now());
  String? _paymentMode;

  String? _amountError;
  String? _paymentModeError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _amountController.text = initial.amount.toString();
      _referenceController.text = initial.reference ?? '';
      _noteController.text = initial.note ?? '';
      _date = initial.date;
      _paymentMode = initial.paymentMode;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = AlgeriaDate.today(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: today.subtract(const Duration(days: 730)),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime.utc(picked.year, picked.month, picked.day));
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final amount = CashRules.parseAmountInput(_amountController.text);
    final paymentMode = _paymentMode;

    String? amountError;
    String? paymentModeError;
    if (amount == null) amountError = l10n.cashExpenseFormAmountInvalid;
    if (paymentMode == null) {
      paymentModeError = l10n.cashReturnFormPaymentModeRequired;
    }
    if (amountError != null || paymentModeError != null) {
      setState(() {
        _amountError = amountError;
        _paymentModeError = paymentModeError;
      });
      unawaited(HapticFeedback.heavyImpact());
      return;
    }

    setState(() {
      _saving = true;
      _amountError = null;
      _paymentModeError = null;
    });

    final reference = _referenceController.text.trim();
    final note = _noteController.text.trim();
    final result = await widget.repository.createReturn(
      clientId: _clientId,
      cashBoxId: widget.cashBoxId,
      siteId: widget.siteId,
      userId: widget.userId,
      amount: amount!,
      date: _date,
      paymentMode: paymentMode!,
      label: cashPaymentModeLabel(l10n, paymentMode),
      reference: reference.isEmpty ? null : reference,
      note: note.isEmpty ? null : note,
      replacing: widget.replacing,
    );
    if (!mounted) return;

    switch (result) {
      case CashSaved():
      case CashAlreadySaved():
        unawaited(HapticFeedback.mediumImpact());
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.cashReturnSavedPending)));
        Navigator.of(context).pop(true);
      case CashTooManyPhotos():
      case CashUnchanged():
      case CashBusy():
        setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.cashReturnFormTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    section(
                      l10n.cashExpenseFormAmount,
                      TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          suffixText: 'DZD',
                          errorText: _amountError,
                        ),
                        onChanged: (_) => setState(() => _amountError = null),
                      ),
                    ),
                    section(
                      l10n.cashExpenseFormDate,
                      OutlinedButton(
                        onPressed: _pickDate,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: LtrText(
                            '${_date.day.toString().padLeft(2, '0')}/'
                            '${_date.month.toString().padLeft(2, '0')}/'
                            '${_date.year}',
                          ),
                        ),
                      ),
                    ),
                    section(
                      l10n.cashTransferPaymentModeLabel,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OptionChips<String>(
                            options: _paymentModes,
                            selected: _paymentMode,
                            searchThreshold: 99,
                            searchText: (code) => code,
                            labelBuilder: (context, code, style) => Text(
                              cashPaymentModeLabel(l10n, code),
                              style: style,
                            ),
                            onSelected: (code) => setState(() {
                              _paymentMode = code;
                              _paymentModeError = null;
                            }),
                          ),
                          if (_paymentModeError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                _paymentModeError!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    section(
                      l10n.cashTransferReferenceLabel,
                      TextField(controller: _referenceController),
                    ),
                    section(
                      l10n.cashExpenseFormNote,
                      TextField(controller: _noteController, maxLines: 3),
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
                  onPressed: _saving ? null : _save,
                  child: Text(l10n.cashExpenseFormSave),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
