import 'dart:async';

import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_categories_remote.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_rules.dart';
import 'package:chantier_mobile/features/cash/domain/cash_settings.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_categories_sheet.dart';
import 'package:chantier_mobile/features/materials/data/photo_capture.dart';
import 'package:chantier_mobile/features/materials/data/photo_files.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/photo_widgets.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Parametres de navigation du formulaire (`extra` de la route) : correction d'une depense,
/// valeurs preremplies (« A verifier »), saisie remplacee.
class CashExpenseFormArgs {
  const CashExpenseFormArgs({this.existing, this.initial, this.replacing});

  final CashExpenseView? existing;
  final CashExpenseDraft? initial;
  final OutboxRow? replacing;
}

/// « Nouvelle depense » ou « Nouvelle avance » (titulaire, ADR 0023, 0026), hors ligne.
///
/// Le `clientId` est cree a l'ouverture du formulaire ; le bouton est inactif des l'appui
/// (anti-doublon).
class CashExpenseFormScreen extends StatefulWidget {
  const CashExpenseFormScreen({
    required this.cashBoxId,
    required this.siteId,
    required this.userId,
    required this.holderName,
    required this.repository,
    required this.capture,
    required this.files,
    this.existing,
    this.initial,
    this.replacing,
    this.categoriesRemote,
    super.key,
  });

  final String cashBoxId;
  final String siteId;
  final String userId;
  final String holderName;
  final CashRepository repository;
  final PhotoCapture capture;
  final PhotoFiles files;

  /// « Corriger » : la depense a modifier. Les justificatifs ne se changent qu'au detail
  /// (« Ajouter un justificatif »), jamais ici.
  final CashExpenseView? existing;

  /// « A verifier » : saisie refusee a corriger, preremplie ; une nouvelle creation remplace
  /// [replacing] (`existing` reste `null`, ce n'est pas une depense connue du serveur).
  final CashExpenseDraft? initial;
  final OutboxRow? replacing;

  /// Droit `CashCategories.Update` : « Nouvelle categorie » et « Gerer les categories » ne sont
  /// proposees qu'avec ce service (en ligne seulement).
  final CashCategoriesRemote? categoriesRemote;

  @override
  State<CashExpenseFormScreen> createState() => _CashExpenseFormScreenState();
}

class _CashExpenseFormScreenState extends State<CashExpenseFormScreen> {
  final String _clientId = generateClientId();
  final _amountController = TextEditingController();
  final _beneficiaryController = TextEditingController();
  final _noteController = TextEditingController();

  bool _loaded = false;
  bool _saving = false;
  CashSettings _settings = const CashSettings();
  List<CashCategoryRow> _categories = const [];
  List<SitePersonRow> _people = const [];

  DateTime _date = AlgeriaDate.today(DateTime.now());
  CashCategoryRow? _category;
  SitePersonRow? _person;
  String? _noProofReasonCode;
  List<CapturedPhoto> _photos = const [];

  String? _amountError;
  String? _categoryError;
  String? _beneficiaryError;
  String? _noteError;
  String? _noProofReasonError;

  bool get _isEdit => widget.existing != null;

  /// En correction : les justificatifs ne changent qu'au detail, jamais ici.
  bool get _hasPhotoAlready {
    final row = widget.existing?.row;
    return row != null && row.photoCount + row.pendingPhotoCount > 0;
  }

  bool get _withPhoto => _isEdit ? _hasPhotoAlready : _photos.isNotEmpty;

  CashExpenseDraft? _draftOf(CashExpenseRow? row) => row == null
      ? null
      : CashExpenseDraft(
          amount: row.amount,
          date: row.date,
          categoryId: row.categoryId,
          tierId: row.tierId,
          beneficiaryName: row.beneficiaryName,
          note: row.note,
          noProofReasonCode: row.noProofReasonCode,
          withPhoto: row.photoCount + row.pendingPhotoCount > 0,
        );

  @override
  void initState() {
    super.initState();
    // [initial] (« A verifier ») prime sur [existing] : la saisie corrigee remplace la ligne
    // du serveur affichee par defaut.
    final seed = widget.initial ?? _draftOf(widget.existing?.row);
    if (seed != null) {
      _date = seed.date;
      _amountController.text = seed.amount.toString();
      _beneficiaryController.text = seed.beneficiaryName ?? '';
      _noteController.text = seed.note ?? '';
      _noProofReasonCode = seed.noProofReasonCode;
    }
    unawaited(_load());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _beneficiaryController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final settings = await widget.repository.settings();
    final categories = await widget.repository.watchCategories().first;
    final people = await widget.repository.watchSitePeople(widget.siteId).first;
    if (!mounted) return;
    final categoryId =
        widget.initial?.categoryId ?? widget.existing?.row.categoryId;
    final tierId = widget.initial?.tierId ?? widget.existing?.row.tierId;
    setState(() {
      _settings = settings;
      _categories = [
        for (final c in categories)
          if (c.isActive) c,
      ];
      _people = people;
      if (categoryId != null) {
        for (final c in _categories) {
          if (c.id == categoryId) _category = c;
        }
        if (tierId != null) {
          for (final p in _people) {
            if (p.tierId == tierId) _person = p;
          }
        }
      }
      _loaded = true;
    });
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
    final category = _category;
    final beneficiaryName = category?.requiresPerson == true
        ? _person?.fullName
        : _beneficiaryController.text.trim().isEmpty
        ? null
        : _beneficiaryController.text.trim();
    final note = _noteController.text.trim();
    final withPhoto = _withPhoto;

    String? amountError;
    String? categoryError;
    String? beneficiaryError;
    String? noteError;
    String? noProofReasonError;

    if (amount == null) amountError = l10n.cashExpenseFormAmountInvalid;
    if (category == null) categoryError = l10n.cashExpenseFormCategoryRequired;
    if (category?.requiresPerson == true && beneficiaryName == null) {
      beneficiaryError = l10n.cashExpenseFormBeneficiaryRequired;
    }
    if (category?.requiresNote == true && note.isEmpty) {
      noteError = l10n.cashExpenseFormNoteRequired;
    }
    if (!withPhoto && _noProofReasonCode == null) {
      noProofReasonError = l10n.cashExpenseFormNoProofReasonRequired;
    }

    if (amountError != null ||
        categoryError != null ||
        beneficiaryError != null ||
        noteError != null ||
        noProofReasonError != null) {
      setState(() {
        _amountError = amountError;
        _categoryError = categoryError;
        _beneficiaryError = beneficiaryError;
        _noteError = noteError;
        _noProofReasonError = noProofReasonError;
      });
      unawaited(HapticFeedback.heavyImpact());
      return;
    }

    setState(() {
      _saving = true;
      _amountError = _categoryError = _beneficiaryError = _noteError = null;
      _noProofReasonError = null;
    });

    final draft = CashExpenseDraft(
      amount: amount!,
      date: _date,
      categoryId: category!.id,
      tierId: category.requiresPerson ? _person?.tierId : null,
      beneficiaryName: beneficiaryName,
      note: note.isEmpty ? null : note,
      noProofReasonCode: withPhoto ? null : _noProofReasonCode,
      withPhoto: withPhoto,
    );
    final categoryName = category.nameFr;
    final label = '$categoryName · ${cashAmountText(amount)}';
    final result = _isEdit
        ? await widget.repository.editExpense(
            view: widget.existing!,
            draft: draft,
            userId: widget.userId,
            clientId: _clientId,
            label: label,
            replacing: widget.replacing,
          )
        : await widget.repository.createExpense(
            clientId: _clientId,
            cashBoxId: widget.cashBoxId,
            siteId: widget.siteId,
            userId: widget.userId,
            holderName: widget.holderName,
            draft: draft,
            label: label,
            photoLabel: l10n.cashExpensePhotoLabel,
            maxPhotos: _settings.maxPhotosPerExpense,
            photos: _photos,
            replacing: widget.replacing,
          );
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case CashSaved():
      case CashAlreadySaved():
        unawaited(HapticFeedback.mediumImpact());
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.cashExpenseSavedPending)),
        );
        Navigator.of(context).pop(true);
      case CashTooManyPhotos():
        setState(() => _saving = false);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.cashExpenseTooManyPhotos(_settings.maxPhotosPerExpense),
            ),
          ),
        );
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
      appBar: AppBar(
        title: Text(
          _isEdit ? l10n.cashExpenseFormEditTitle : l10n.cashExpenseFormTitle,
        ),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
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
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(
                                suffixText: 'DZD',
                                errorText: _amountError,
                              ),
                              onChanged: (_) =>
                                  setState(() => _amountError = null),
                            ),
                          ),
                          section(l10n.cashExpenseFormDate, _dateField(l10n)),
                          section(
                            l10n.cashExpenseFormCategory,
                            _categorySection(l10n),
                          ),
                          if (_category != null)
                            section(
                              l10n.cashExpenseFormBeneficiary,
                              _beneficiarySection(l10n),
                            ),
                          section(
                            l10n.cashExpenseFormNote,
                            TextField(
                              controller: _noteController,
                              maxLength: _settings.noteMaxLength,
                              maxLines: 3,
                              decoration: InputDecoration(
                                errorText: _noteError,
                              ),
                              onChanged: (_) =>
                                  setState(() => _noteError = null),
                            ),
                          ),
                          if (!_isEdit)
                            section(
                              l10n.cashExpenseFormPhotos,
                              PhotoCaptureSection(
                                ownerUserId: widget.userId,
                                capture: widget.capture,
                                files: widget.files,
                                photos: _photos,
                                maxPhotos: _settings.maxPhotosPerExpense,
                                maxBytes: _settings.maxPhotoBytes,
                                addLabel: l10n.cashExpenseFormTakePhoto,
                                onChanged: (photos) => setState(() {
                                  _photos = photos;
                                  if (photos.isNotEmpty) {
                                    _noProofReasonError = null;
                                  }
                                }),
                              ),
                            ),
                          if (!_withPhoto)
                            section(
                              l10n.cashExpenseFormNoProofReason,
                              _noProofReasonSection(l10n),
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

  Widget _dateField(AppLocalizations l10n) => OutlinedButton(
    onPressed: _pickDate,
    child: Align(
      alignment: Alignment.centerLeft,
      child: LtrText(
        '${_date.day.toString().padLeft(2, '0')}/'
        '${_date.month.toString().padLeft(2, '0')}/'
        '${_date.year}',
      ),
    ),
  );

  /// Relit les categories apres une gestion : la selection reste si elle est encore proposee ;
  /// [select] (categorie creee) la remplace.
  Future<void> _reloadCategories({CashCategoryRow? select}) async {
    final all = await widget.repository.watchCategories().first;
    if (!mounted) return;
    setState(() {
      _categories = [
        for (final c in all)
          if (c.isActive) c,
      ];
      final wanted = select?.id ?? _category?.id;
      CashCategoryRow? found;
      for (final c in _categories) {
        if (c.id == wanted) found = c;
      }
      if (found?.id != _category?.id) {
        _person = null;
        _categoryError = null;
      }
      _category = found;
    });
  }

  Future<void> _newCategory() async {
    final remote = widget.categoriesRemote;
    if (remote == null) return;
    final created = await showCashCategoryEditor(
      context,
      remote: remote,
      repository: widget.repository,
    );
    if (created != null) await _reloadCategories(select: created);
  }

  Future<void> _manageCategories() async {
    final remote = widget.categoriesRemote;
    if (remote == null) return;
    await showCashCategoriesSheet(
      context,
      remote: remote,
      repository: widget.repository,
    );
    await _reloadCategories();
  }

  Widget _categorySection(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OptionChips<CashCategoryRow>(
        options: _categories,
        selected: _category,
        searchText: (c) => c.nameFr,
        labelBuilder: (context, category, style) =>
            Text(category.nameFr, style: style),
        onSelected: (category) => setState(() {
          _category = category;
          _person = null;
          _categoryError = null;
        }),
        trailing: [
          if (widget.categoriesRemote != null) ...[
            OptionChip(
              selected: false,
              onSelected: _newCategory,
              child: (style) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 20),
                  const SizedBox(width: 4),
                  Text(l10n.cashCategoryNew, style: style),
                ],
              ),
            ),
            OptionChip(
              selected: false,
              onSelected: _manageCategories,
              child: (style) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.tune, size: 20),
                  const SizedBox(width: 4),
                  Text(l10n.cashCategoriesManage, style: style),
                ],
              ),
            ),
          ],
        ],
      ),
      if (_categoryError != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _categoryError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );

  Widget _beneficiarySection(AppLocalizations l10n) {
    if (_category!.requiresPerson) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OptionChips<SitePersonRow>(
            options: _people,
            selected: _person,
            searchText: (p) => p.fullName,
            labelBuilder: (context, person, style) =>
                Text(person.fullName, style: style),
            onSelected: (person) => setState(() {
              _person = person;
              _beneficiaryError = null;
            }),
          ),
          if (_beneficiaryError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _beneficiaryError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      );
    }
    return TextField(
      controller: _beneficiaryController,
      maxLength: _settings.beneficiaryMaxLength,
      decoration: InputDecoration(errorText: _beneficiaryError),
      onChanged: (_) => setState(() => _beneficiaryError = null),
    );
  }

  Widget _noProofReasonSection(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OptionChips<String>(
        options: _settings.reasons['noProof'] ?? const [],
        selected: _noProofReasonCode,
        searchThreshold: 99,
        searchText: (code) => code,
        labelBuilder: (context, code, style) =>
            Text(cashReasonLabel(l10n, code), style: style),
        onSelected: (code) => setState(() {
          _noProofReasonCode = code;
          _noProofReasonError = null;
        }),
      ),
      if (_noProofReasonError != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _noProofReasonError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );
}
