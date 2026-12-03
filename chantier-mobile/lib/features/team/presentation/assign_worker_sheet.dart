import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/new_worker_sheet.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Un ouvrier que l'on peut choisir : deja sur le chantier, ou de l'annuaire (affecte d'office
/// a l'enregistrement du travail, comme sur le web).
class WorkerChoice {
  const WorkerChoice({
    required this.tierId,
    required this.name,
    required this.trades,
    required this.onSite,
  });

  final String tierId;
  final String name;
  final List<TierTradeResponse> trades;
  final bool onSite;
}

/// « Ajouter un ouvrier » sur une zone : ouvrier, metier, unite, quantite, date prevue.
/// Renvoie `true` quand le travail est confie.
Future<bool?> showAssignWorkerSheet(
  BuildContext context, {
  required TeamRemote remote,
  required String siteId,
  required String zoneId,
  required String zoneTitle,
  required double? area,
  required bool canBrowseDirectory,
  required bool canCreateWorker,
  required bool canAssignToSite,
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _AssignWorkerSheet(
    remote: remote,
    siteId: siteId,
    zoneId: zoneId,
    zoneTitle: zoneTitle,
    area: area,
    canBrowseDirectory: canBrowseDirectory,
    canCreateWorker: canCreateWorker,
    canAssignToSite: canAssignToSite,
  ),
);

class _AssignWorkerSheet extends StatefulWidget {
  const _AssignWorkerSheet({
    required this.remote,
    required this.siteId,
    required this.zoneId,
    required this.zoneTitle,
    required this.area,
    required this.canBrowseDirectory,
    required this.canCreateWorker,
    required this.canAssignToSite,
  });

  final TeamRemote remote;
  final String siteId;
  final String zoneId;
  final String zoneTitle;
  final double? area;
  final bool canBrowseDirectory;
  final bool canCreateWorker;
  final bool canAssignToSite;

  @override
  State<_AssignWorkerSheet> createState() => _AssignWorkerSheetState();
}

class _AssignWorkerSheetState extends State<_AssignWorkerSheet> {
  final _clientId = generateClientId();
  final _search = TextEditingController();
  late final TextEditingController _quantity = TextEditingController(
    text: widget.area == null ? '' : numberText(widget.area!),
  );
  var _workers = <WorkerChoice>[];
  var _loading = true;
  String? _error;
  String? _workerId;
  String? _tradeId;
  var _unit = MeasureUnit.m2;
  DateTime _date = _today();
  var _submitted = false;
  var _saving = false;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    _quantity.dispose();
    super.dispose();
  }

  WorkerChoice? get _selected {
    for (final worker in _workers) {
      if (worker.tierId == _workerId) return worker;
    }
    return null;
  }

  Future<void> _load({String? query}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final onSite = await widget.remote.siteWorkers(widget.siteId);
      final needle = (query ?? '').trim().toLowerCase();
      final choices = <WorkerChoice>[
        for (final worker in onSite)
          if (worker.isActive &&
              (needle.isEmpty ||
                  worker.fullName.toLowerCase().contains(needle)))
            WorkerChoice(
              tierId: worker.tierId,
              name: worker.fullName,
              trades: worker.trades,
              onSite: true,
            ),
      ];
      if (widget.canBrowseDirectory) {
        final onSiteIds = {for (final worker in onSite) worker.tierId};
        final directory = await widget.remote.directory(query: query);
        for (final tier in directory) {
          if (!onSiteIds.contains(tier.id)) {
            choices.add(
              WorkerChoice(
                tierId: tier.id,
                name: tier.fullName,
                trades: tier.trades,
                onSite: false,
              ),
            );
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _workers = choices;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = apiErrorMessage(AppLocalizations.of(context), error);
      });
    }
  }

  void _pick(WorkerChoice worker) => setState(() {
    _workerId = worker.tierId;
    _tradeId = worker.trades.isEmpty ? null : worker.trades.first.tradeId;
  });

  Future<void> _newWorker() async {
    final tier = await showNewWorkerSheet(
      context,
      remote: widget.remote,
      siteId: widget.siteId,
      canAssignToSite: widget.canAssignToSite,
    );
    if (tier == null || !mounted) return;
    _search.clear();
    await _load();
    final created = _workers.where((worker) => worker.tierId == tier.id);
    if (created.isNotEmpty && mounted) _pick(created.first);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    final quantity = parseQuantityInput(_quantity.text);
    if (_workerId == null || _tradeId == null || quantity == null) return;
    setState(() => _saving = true);
    try {
      await widget.remote.assignTask(
        siteId: widget.siteId,
        clientId: _clientId,
        tierId: _workerId!,
        tradeId: _tradeId!,
        zoneId: widget.zoneId,
        unit: _unit,
        quantity: quantity,
        plannedDate: _date,
      );
      if (mounted) Navigator.of(context).pop(true);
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
    final selected = _selected;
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
            Text(l10n.taskAssignTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(widget.zoneTitle, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            Text(l10n.taskWorker, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (widget.canBrowseDirectory)
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.workersSearchHint,
                ),
                onSubmitted: (value) => _load(query: value),
              ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_workers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.taskNoWorkerYet),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final worker in _workers)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: AppSizes.minTapTarget + 8,
                        selected: worker.tierId == _workerId,
                        leading: Icon(
                          worker.tierId == _workerId
                              ? Icons.check_circle
                              : worker.onSite
                              ? Icons.engineering
                              : Icons.person_add_alt,
                        ),
                        title: Text(Formatters.isolateName(worker.name)),
                        subtitle: Text(
                          [
                            for (final trade in worker.trades)
                              tradeName(language, trade.nameFr, trade.nameAr),
                            if (!worker.onSite) l10n.workersToRecruit,
                          ].join(' · '),
                        ),
                        onTap: () => _pick(worker),
                      ),
                  ],
                ),
              ),
            if (widget.canCreateWorker)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _newWorker,
                  icon: const Icon(Icons.person_add),
                  label: Text(l10n.workerNew),
                ),
              ),
            if (_submitted && _workerId == null)
              Text(
                l10n.taskWorkerRequired,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            if (selected != null && selected.trades.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.taskTrade, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final trade in selected.trades)
                    ChoiceChip(
                      label: Text(
                        tradeName(language, trade.nameFr, trade.nameAr),
                      ),
                      selected: _tradeId == trade.tradeId,
                      onSelected: (_) =>
                          setState(() => _tradeId = trade.tradeId),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _quantity,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.taskQuantity,
                      errorText:
                          _submitted &&
                              parseQuantityInput(_quantity.text) == null
                          ? l10n.taskQuantityInvalid
                          : null,
                      errorMaxLines: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<MeasureUnit>(
                    initialValue: _unit,
                    decoration: InputDecoration(labelText: l10n.taskUnit),
                    items: [
                      for (final unit in workUnits)
                        DropdownMenuItem(
                          value: unit,
                          child: Text(unitLabel(l10n, unit.json ?? '')),
                        ),
                    ],
                    onChanged: (unit) =>
                        setState(() => _unit = unit ?? MeasureUnit.m2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text(
                '${l10n.taskPlannedDate} : '
                '${Formatters.isolateLtr(Formatters.date(_date))}',
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  AppSizes.primaryButtonHeight,
                ),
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
              onPressed: _saving ? null : _save,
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
