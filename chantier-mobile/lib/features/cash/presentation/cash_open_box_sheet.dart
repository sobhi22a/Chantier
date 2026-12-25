import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/domain/cash_rules.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const List<String> _paymentModes = ['Cash', 'Cheque', 'BankTransfer'];

/// Longueur maximale de la reference (comme le serveur).
const int cashReferenceMaxLength = 50;

/// Longueur maximale de la remarque d'une remise.
const int cashTransferNoteMaxLength = 200;

/// Seuil « solde bas » : 0 ou plus, 2 decimales au plus ; vide : pas de seuil. `null` si invalide.
double? parseCashThresholdInput(String input) {
  final text = input.trim().replaceAll(',', '.');
  if (text.isEmpty) return null;
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) return null;
  return double.parse(text);
}

/// « Nouvelle caisse » (direction, `CashBoxes.Manage`) : un chef, un chantier, un premier montant
/// (a confirmer par le chef), un mode de paiement et un seuil facultatif. **En ligne seulement.**
/// Renvoie la caisse ouverte, `null` si l'utilisateur renonce.
Future<CashBoxDetailResponse?> showCashOpenBoxSheet(
  BuildContext context, {
  required CashFollowRemote remote,
}) => showModalBottomSheet<CashBoxDetailResponse>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _OpenBoxSheet(remote: remote),
);

class _OpenBoxSheet extends StatefulWidget {
  const _OpenBoxSheet({required this.remote});

  final CashFollowRemote remote;

  @override
  State<_OpenBoxSheet> createState() => _OpenBoxSheetState();
}

class _OpenBoxSheetState extends State<_OpenBoxSheet> {
  /// Cree a l'ouverture : un double appui ne cree qu'une caisse (regle 6).
  final String _clientId = generateClientId();
  final _amount = TextEditingController();
  final _threshold = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();

  var _loading = true;
  var _saving = false;
  var _enabled = true;
  ApiException? _loadError;
  List<CashEligibleHolder> _holders = const [];
  CashEligibleHolder? _holder;
  CashSiteRef? _site;
  String _paymentMode = 'Cash';
  var _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amount.dispose();
    _threshold.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final enabled = await widget.remote.openingEnabled();
      final holders = enabled
          ? (await widget.remote.eligibleHolders()).items
          : const <CashEligibleHolder>[];
      if (!mounted) return;
      setState(() {
        _enabled = enabled;
        _holders = holders;
        _loading = false;
        // Un seul chef possible : choisi d'office.
        if (holders.length == 1) _pickHolder(holders.first);
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  void _pickHolder(CashEligibleHolder holder) {
    _holder = holder;
    // Un seul chantier possible : choisi d'office ; sinon l'ancien choix ne vaut plus.
    _site = holder.sites.length == 1 ? holder.sites.first : null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
    });
    final amount = CashRules.parseAmountInput(_amount.text);
    final thresholdText = _threshold.text.trim();
    final threshold = parseCashThresholdInput(thresholdText);
    final holder = _holder;
    final site = _site;
    if (holder == null ||
        site == null ||
        amount == null ||
        (thresholdText.isNotEmpty && threshold == null)) {
      return;
    }
    setState(() => _saving = true);
    try {
      final opened = await widget.remote.openBox(
        clientId: _clientId,
        holderUserId: holder.userId,
        siteId: site.siteId,
        amount: amount.toDouble(),
        paymentMode: _paymentMode,
        lowBalanceThreshold: threshold,
        reference: _reference.text,
        note: _note.text,
      );
      if (mounted) Navigator.of(context).pop(opened);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is NetworkApiException || error is TimeoutApiException
            ? l10n.cashOpenNeedsNetwork
            : apiErrorMessage(l10n, error);
      });
    }
  }

  String _siteLabel(CashSiteRef site) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final name = arabic ? site.nameAr ?? site.name : site.name;
    return '${site.code} · $name';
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

  Widget _errorText(String text) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  Widget _form(AppLocalizations l10n) {
    final amountInvalid =
        _submitted && CashRules.parseAmountInput(_amount.text) == null;
    final thresholdText = _threshold.text.trim();
    final thresholdInvalid =
        _submitted &&
        thresholdText.isNotEmpty &&
        parseCashThresholdInput(thresholdText) == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(
          l10n.cashOpenHolder,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OptionChips<CashEligibleHolder>(
                options: _holders,
                selected: _holder,
                searchText: (holder) => holder.fullName,
                labelBuilder: (context, holder, style) =>
                    Text(Formatters.isolateName(holder.fullName), style: style),
                onSelected: (holder) => setState(() => _pickHolder(holder)),
              ),
              if (_submitted && _holder == null)
                _errorText(l10n.cashOpenHolderRequired),
            ],
          ),
        ),
        if (_holder != null)
          _section(
            l10n.cashOpenSite,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OptionChips<CashSiteRef>(
                  options: _holder!.sites,
                  selected: _site,
                  searchText: _siteLabel,
                  labelBuilder: (context, site, style) =>
                      Text(_siteLabel(site), style: style),
                  onSelected: (site) => setState(() => _site = site),
                ),
                if (_submitted && _site == null)
                  _errorText(l10n.cashOpenSiteRequired),
              ],
            ),
          ),
        _section(
          l10n.cashOpenAmount,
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
          l10n.cashTransferReferenceLabel,
          TextField(
            controller: _reference,
            maxLength: cashReferenceMaxLength,
            textDirection: TextDirection.ltr,
          ),
        ),
        _section(
          l10n.cashExpenseFormNote,
          TextField(
            controller: _note,
            maxLength: cashTransferNoteMaxLength,
            maxLines: 2,
          ),
        ),
        _section(
          l10n.cashOpenThreshold,
          TextField(
            controller: _threshold,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              suffixText: 'DZD',
              errorText: thresholdInvalid
                  ? l10n.cashOpenThresholdInvalid
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_error != null) _errorText(_error!),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
          ),
          child: _saving
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              : Text(l10n.cashOpenSubmit),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final Widget body;
    if (_loading) {
      body = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_loadError != null) {
      final offline =
          _loadError is NetworkApiException ||
          _loadError is TimeoutApiException;
      body = Column(
        children: [
          Text(
            offline
                ? l10n.cashOpenNeedsNetwork
                : apiErrorMessage(l10n, _loadError!),
          ),
          TextButton(onPressed: _load, child: Text(l10n.actionRetry)),
        ],
      );
    } else if (!_enabled) {
      body = Text(l10n.cashOpenClosed);
    } else if (_holders.isEmpty) {
      body = Text(l10n.cashOpenNoHolder);
    } else {
      body = _form(l10n);
    }
    return Padding(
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
            Text(l10n.cashOpenTitle, style: theme.textTheme.titleLarge),
            body,
          ],
        ),
      ),
    );
  }
}
