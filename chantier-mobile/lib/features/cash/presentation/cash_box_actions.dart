import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/domain/cash_rules.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_open_box_sheet.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/features/materials/domain/algeria_date.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Actions de la direction sur une caisse (`CashBoxes.Manage`), **en ligne seulement** : alimenter,
// constater une restitution, regler le seuil, annuler ou contester une remise, cloturer.
// Memes regles que le back-office web (BoxPanel, FundingModal, CloseBoxDialog, ThresholdForm).

const List<String> _paymentModes = ['Cash', 'Cheque', 'BankTransfer'];

String _failure(AppLocalizations l10n, ApiException error) =>
    error is NetworkApiException || error is TimeoutApiException
    ? l10n.cashFollowNeedsNetwork
    : apiErrorMessage(l10n, error);

/// Cadre commun des feuilles : clavier, defilement, titre.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        0,
        AppSizes.screenPadding,
        AppSizes.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          ...children,
        ],
      ),
    ),
  );
}

Widget _section(BuildContext context, String label, Widget child) => Padding(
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

Widget _errorText(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.only(top: 8),
  child: Text(
    text,
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  ),
);

Widget _submitButton({
  required bool saving,
  required VoidCallback onPressed,
  required String label,
  Color? color,
}) => Padding(
  padding: const EdgeInsets.only(top: 16),
  child: FilledButton(
    onPressed: saving ? null : onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
      backgroundColor: color,
    ),
    child: saving
        ? const SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 3),
          )
        : Text(label),
  ),
);

// ---------------------------------------------------------------- alimenter / restitution constatee

/// « Alimenter » (`observed: false`) ou « Constater une restitution » (`observed: true`) : montant,
/// date de remise (jamais future), mode de paiement, reference et remarque (obligatoire pour une
/// restitution constatee). Renvoie le resultat du serveur, `null` si l'utilisateur renonce.
Future<CashTransferResult?> showCashTransferSheet(
  BuildContext context, {
  required CashFollowRemote remote,
  required CashBoxResponse box,
  required bool observed,
}) => showModalBottomSheet<CashTransferResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _TransferSheet(remote: remote, box: box, observed: observed),
);

class _TransferSheet extends StatefulWidget {
  const _TransferSheet({
    required this.remote,
    required this.box,
    required this.observed,
  });

  final CashFollowRemote remote;
  final CashBoxResponse box;
  final bool observed;

  @override
  State<_TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends State<_TransferSheet> {
  /// Cree a l'ouverture : un double appui ne cree qu'une remise (regle 6).
  final String _clientId = generateClientId();
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();
  late final DateTime _today = AlgeriaDate.today(DateTime.now());
  late DateTime _date = _today;
  String _paymentMode = 'Cash';
  var _submitted = false;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_today.year - 1),
      lastDate: _today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
    });
    final amount = CashRules.parseAmountInput(_amount.text);
    final noteMissing = widget.observed && _note.text.trim().isEmpty;
    if (amount == null || noteMissing || _date.isAfter(_today)) return;
    setState(() => _saving = true);
    try {
      final result = widget.observed
          ? await widget.remote.observedReturn(
              widget.box.id,
              clientId: _clientId,
              amount: amount.toDouble(),
              date: _date,
              paymentMode: _paymentMode,
              reference: _reference.text,
              reasonNote: _note.text,
            )
          : await widget.remote.fund(
              widget.box.id,
              clientId: _clientId,
              amount: amount.toDouble(),
              date: _date,
              paymentMode: _paymentMode,
              reference: _reference.text,
              note: _note.text,
            );
      if (mounted) Navigator.of(context).pop(result);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _failure(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amountInvalid =
        _submitted && CashRules.parseAmountInput(_amount.text) == null;
    final noteInvalid =
        _submitted && widget.observed && _note.text.trim().isEmpty;
    return _SheetFrame(
      title: widget.observed
          ? l10n.cashFollowObservedReturnTitle
          : l10n.cashFollowFundTitle,
      children: [
        _section(
          context,
          l10n.cashFollowFundAmount,
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              suffixText: 'DZD',
              errorText: amountInvalid
                  ? l10n.cashExpenseFormAmountInvalid
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        _section(
          context,
          l10n.cashFollowTransferDate,
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(Formatters.isolateLtr(Formatters.date(_date))),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
          ),
        ),
        _section(
          context,
          l10n.cashTransferPaymentModeLabel,
          OptionChips<String>(
            options: _paymentModes,
            selected: _paymentMode,
            searchThreshold: 99,
            searchText: (code) => code,
            labelBuilder: (context, code, style) =>
                Text(cashPaymentModeLabel(l10n, code), style: style),
            onSelected: (code) => setState(() => _paymentMode = code),
          ),
        ),
        _section(
          context,
          l10n.cashTransferReferenceLabel,
          TextField(
            controller: _reference,
            maxLength: cashReferenceMaxLength,
            textDirection: TextDirection.ltr,
          ),
        ),
        _section(
          context,
          widget.observed
              ? l10n.cashFollowObservedReturnNote
              : l10n.cashExpenseFormNote,
          TextField(
            controller: _note,
            maxLength: cashTransferNoteMaxLength,
            maxLines: 2,
            decoration: InputDecoration(
              errorText: noteInvalid ? l10n.cashFollowNoteRequired : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_error != null) _errorText(context, _error!),
        _submitButton(
          saving: _saving,
          onPressed: _save,
          label: widget.observed
              ? l10n.cashFollowObservedReturn
              : l10n.cashFollowFund,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- seuil « solde bas »

/// Regle ou retire (champ vide) le seuil « solde bas » de la caisse. Renvoie la caisse mise a jour.
Future<CashBoxResponse?> showCashThresholdSheet(
  BuildContext context, {
  required CashFollowRemote remote,
  required CashBoxResponse box,
}) => showModalBottomSheet<CashBoxResponse>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _ThresholdSheet(remote: remote, box: box),
);

class _ThresholdSheet extends StatefulWidget {
  const _ThresholdSheet({required this.remote, required this.box});

  final CashFollowRemote remote;
  final CashBoxResponse box;

  @override
  State<_ThresholdSheet> createState() => _ThresholdSheetState();
}

class _ThresholdSheetState extends State<_ThresholdSheet> {
  late final _threshold = TextEditingController(
    text: widget.box.lowBalanceThreshold == null
        ? ''
        : widget.box.lowBalanceThreshold!.toStringAsFixed(2),
  );
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _threshold.dispose();
    super.dispose();
  }

  bool get _invalid =>
      _threshold.text.trim().isNotEmpty &&
      parseCashThresholdInput(_threshold.text) == null;

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    if (_invalid) {
      setState(() {});
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final box = await widget.remote.setThreshold(
        widget.box,
        parseCashThresholdInput(_threshold.text),
      );
      if (mounted) Navigator.of(context).pop(box);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _failure(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SheetFrame(
      title: l10n.cashFollowThreshold,
      children: [
        _section(
          context,
          l10n.cashFollowThresholdHelp,
          TextField(
            controller: _threshold,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              suffixText: 'DZD',
              errorText: _invalid ? l10n.cashOpenThresholdInvalid : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_error != null) _errorText(context, _error!),
        _submitButton(
          saving: _saving,
          onPressed: _save,
          label: l10n.actionConfirm,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- remarque obligatoire (annuler, contester)

/// Feuille « une remarque obligatoire puis une action » : annuler une alimentation ou une
/// restitution, contester une restitution. [submit] fait l'appel ; une erreur s'affiche dans la
/// feuille, qui reste ouverte. Renvoie `true` si l'action a abouti.
Future<bool> showCashNoteSheet(
  BuildContext context, {
  required String title,
  required String hint,
  required String confirmLabel,
  required Future<void> Function(String note) submit,
  bool destructive = true,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _NoteSheet(
        title: title,
        hint: hint,
        confirmLabel: confirmLabel,
        submit: submit,
        destructive: destructive,
      ),
    ) ??
    false;

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({
    required this.title,
    required this.hint,
    required this.confirmLabel,
    required this.submit,
    required this.destructive,
  });

  final String title;
  final String hint;
  final String confirmLabel;
  final Future<void> Function(String note) submit;
  final bool destructive;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _note = TextEditingController();
  var _submitted = false;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (_note.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await widget.submit(_note.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _failure(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SheetFrame(
      title: widget.title,
      children: [
        _section(
          context,
          widget.hint,
          TextField(
            controller: _note,
            maxLength: cashTransferNoteMaxLength,
            maxLines: 3,
            decoration: InputDecoration(
              errorText: _submitted && _note.text.trim().isEmpty
                  ? l10n.cashFollowNoteRequired
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_error != null) _errorText(context, _error!),
        _submitButton(
          saving: _saving,
          onPressed: _save,
          label: widget.confirmLabel,
          color: widget.destructive
              ? Theme.of(context).colorScheme.error
              : null,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- cloture

/// Cloture la caisse apres avoir dit ce qui l'empeche encore (solde, remises, depenses a controler).
/// Renvoie `true` si la caisse est cloturee.
Future<bool> showCashCloseDialog(
  BuildContext context, {
  required CashFollowRemote remote,
  required CashBoxResponse box,
  required CashClosureBlockers? blockers,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) =>
          _CloseDialog(remote: remote, box: box, blockers: blockers),
    ) ??
    false;

class _CloseDialog extends StatefulWidget {
  const _CloseDialog({
    required this.remote,
    required this.box,
    required this.blockers,
  });

  final CashFollowRemote remote;
  final CashBoxResponse box;
  final CashClosureBlockers? blockers;

  @override
  State<_CloseDialog> createState() => _CloseDialogState();
}

class _CloseDialogState extends State<_CloseDialog> {
  var _saving = false;
  String? _error;

  Future<void> _close() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.remote.closeBox(widget.box.id);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _failure(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final blockers = widget.blockers;
    final hasBalance = blockers != null && blockers.balance != 0;
    final pending = blockers?.pendingTransfers ?? const <String>[];
    final toControl = blockers?.expensesToControl ?? const <String>[];
    final blocked = hasBalance || pending.isNotEmpty || toControl.isNotEmpty;
    return AlertDialog(
      title: Text(l10n.cashFollowClose),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cashFollowCloseIntro(
                Formatters.isolateName(widget.box.holderName),
              ),
            ),
            const SizedBox(height: 12),
            if (blocked) ...[
              Text(
                l10n.cashFollowCloseBlocked,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (hasBalance)
                Text(
                  l10n.cashFollowCloseBalance(cashMoneyText(blockers.balance)),
                ),
              if (pending.isNotEmpty)
                Text(
                  l10n.cashFollowClosePending(
                    Formatters.isolateLtr(pending.join(', ')),
                  ),
                ),
              if (toControl.isNotEmpty)
                Text(
                  l10n.cashFollowCloseToControl(
                    Formatters.isolateLtr(toControl.join(', ')),
                  ),
                ),
            ] else
              Text(l10n.cashFollowCloseReady),
            if (_error != null) _errorText(context, _error!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _saving || blocked ? null : _close,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: _saving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.cashFollowClose),
        ),
      ],
    );
  }
}
