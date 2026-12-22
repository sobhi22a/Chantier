import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// « Nouvel ouvrier » : cree la personne puis l'affecte au chantier. Renvoie l'ouvrier cree
/// (ou `null` si la feuille est fermee). Le `clientId` est cree a l'ouverture : un double appui
/// ne cree qu'un seul ouvrier.
Future<TierResponse?> showNewWorkerSheet(
  BuildContext context, {
  required TeamRemote remote,
  required String siteId,
  required bool canAssignToSite,
}) => showModalBottomSheet<TierResponse>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _NewWorkerSheet(
    remote: remote,
    siteId: siteId,
    canAssignToSite: canAssignToSite,
  ),
);

/// « Modifier l'ouvrier » : nom, telephone et metiers d'un ouvrier existant. Renvoie l'ouvrier
/// modifie (ou `null` si la feuille est fermee).
Future<TierResponse?> showEditWorkerSheet(
  BuildContext context, {
  required TeamRemote remote,
  required String tierId,
}) => showModalBottomSheet<TierResponse>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _NewWorkerSheet(
    remote: remote,
    siteId: '',
    canAssignToSite: false,
    editTierId: tierId,
  ),
);

class _NewWorkerSheet extends StatefulWidget {
  const _NewWorkerSheet({
    required this.remote,
    required this.siteId,
    required this.canAssignToSite,
    this.editTierId,
  });

  final TeamRemote remote;
  final String siteId;
  final bool canAssignToSite;

  /// Renseigne : la feuille modifie cet ouvrier au lieu d'en creer un.
  final String? editTierId;

  @override
  State<_NewWorkerSheet> createState() => _NewWorkerSheetState();
}

class _NewWorkerSheetState extends State<_NewWorkerSheet> {
  final _clientId = generateClientId();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _selected = <String>{};
  List<TradeResponse>? _trades;
  TierResponse? _current;
  String? _error;
  var _saving = false;
  var _submitted = false;

  bool get _editing => widget.editTierId != null;

  @override
  void initState() {
    super.initState();
    _loadTrades();
    if (_editing) _loadWorker();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _loadTrades() async {
    try {
      final trades = await widget.remote.trades();
      if (mounted) setState(() => _trades = trades);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _trades = const [];
          _error = apiErrorMessage(AppLocalizations.of(context), error);
        });
      }
    }
  }

  Future<void> _loadWorker() async {
    try {
      final tier = await widget.remote.worker(widget.editTierId!);
      if (!mounted) return;
      setState(() {
        _current = tier;
        _name.text = tier.fullName;
        _phone.text = tier.phone ?? '';
        _selected
          ..clear()
          ..addAll(tier.trades.map((trade) => trade.tradeId));
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(
          () => _error = apiErrorMessage(AppLocalizations.of(context), error),
        );
      }
    }
  }

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (_name.text.trim().isEmpty || _selected.isEmpty) return;
    final current = _current;
    if (_editing && current == null) return;
    setState(() => _saving = true);
    try {
      final TierResponse tier;
      if (current != null) {
        tier = await widget.remote.updateWorker(
          current: current,
          fullName: _name.text,
          tradeIds: _selected.toList(),
          phone: _phone.text,
        );
      } else {
        tier = await widget.remote.createWorker(
          clientId: _clientId,
          fullName: _name.text,
          tradeIds: _selected.toList(),
          phone: _phone.text,
        );
        if (widget.canAssignToSite) {
          await widget.remote.assignToSite(widget.siteId, tier.id);
        }
      }
      if (mounted) Navigator.of(context).pop(tier);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = apiErrorMessage(AppLocalizations.of(context), error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final trades = _trades;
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
            Text(
              _editing ? l10n.workerEdit : l10n.workerNew,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.workerFullName,
                errorText: _submitted && _name.text.trim().isEmpty
                    ? l10n.workerNameRequired
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.workerPhone),
            ),
            const SizedBox(height: 16),
            Text(l10n.workerTrades, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (trades == null)
              const Center(child: CircularProgressIndicator())
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final trade in trades)
                    FilterChip(
                      label: Text(
                        tradeName(language, trade.nameFr, trade.nameAr),
                      ),
                      selected: _selected.contains(trade.id),
                      onSelected: (value) => setState(
                        () => value
                            ? _selected.add(trade.id)
                            : _selected.remove(trade.id),
                      ),
                    ),
                ],
              ),
            if (_submitted && _selected.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.workerTradesRequired,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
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
              onPressed: _saving || (_editing && _current == null)
                  ? null
                  : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  AppSizes.primaryButtonHeight,
                ),
              ),
              child: _saving
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : Text(l10n.teamSave),
            ),
          ],
        ),
      ),
    );
  }
}
