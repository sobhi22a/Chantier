import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/unit_names.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/features/settings/data/units_remote.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Unites de mesure (Metre carre, Tonne...) : liste, modification des noms et symboles,
/// activation. Reserve a `Units.Update` ; en ligne seulement. Les codes et conversions du contrat
/// (sac, kg, T) ne changent jamais : une unite ne se cree ni ne se supprime ici.
class UnitsScreen extends StatefulWidget {
  const UnitsScreen({required this.remote, super.key});

  final UnitsRemote remote;

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  var _units = <UnitName>[];
  var _loading = true;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final units = await widget.remote.list(includeInactive: true);
      UnitNames.replace(units);
      if (!mounted) return;
      setState(() {
        _units = units;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  /// Remplace une unite modifiee et memorise la liste pour tous les ecrans.
  void _replace(UnitName updated) {
    setState(() {
      _units = [
        for (final unit in _units)
          if (unit.code == updated.code) updated else unit,
      ];
    });
    UnitNames.replace(_units);
  }

  Future<void> _toggle(UnitName unit, {required bool active}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      _replace(await widget.remote.setActive(unit, active: active));
      messenger.showSnackBar(
        SnackBar(
          content: Text(active ? l10n.unitActivated : l10n.unitDeactivated),
        ),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(l10n, error))),
      );
    }
  }

  Future<void> _edit(UnitName unit) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final updated = await showModalBottomSheet<UnitName>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _UnitEditSheet(unit: unit, remote: widget.remote),
    );
    if (updated == null) return;
    _replace(updated);
    messenger.showSnackBar(SnackBar(content: Text(l10n.unitSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final error = _error;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.unitsTitle),
        actions: [
          IconButton(
            tooltip: l10n.actionRefresh,
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          children: [
            Text(l10n.unitsHelp, style: theme.textTheme.bodyMedium),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error is NetworkApiException || error is TimeoutApiException
                      ? l10n.unitsOnlineOnly
                      : apiErrorMessage(l10n, error),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (_loading && _units.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            for (final unit in _units)
              Card(
                margin: const EdgeInsets.only(top: 8),
                color: unit.isActive ? null : AppColors.surfaceContainer,
                child: ListTile(
                  minTileHeight: AppSizes.primaryButtonHeight,
                  onTap: () => _edit(unit),
                  leading: Container(
                    constraints: const BoxConstraints(minWidth: 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: LtrText(
                      unit.symbol(language),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                  title: Text(Formatters.isolateName(unit.name(language))),
                  subtitle: Text(
                    [
                      Formatters.isolateLtr(unit.code),
                      if (!unit.isActive) l10n.unitInactiveBadge,
                    ].join(' · '),
                  ),
                  trailing: Switch(
                    value: unit.isActive,
                    onChanged: (value) => _toggle(unit, active: value),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UnitEditSheet extends StatefulWidget {
  const _UnitEditSheet({required this.unit, required this.remote});

  final UnitName unit;
  final UnitsRemote remote;

  @override
  State<_UnitEditSheet> createState() => _UnitEditSheetState();
}

class _UnitEditSheetState extends State<_UnitEditSheet> {
  late final _nameFr = TextEditingController(text: widget.unit.nameFr);
  late final _nameAr = TextEditingController(text: widget.unit.nameAr ?? '');
  late final _symbolFr = TextEditingController(text: widget.unit.symbolFr);
  late final _symbolAr = TextEditingController(
    text: widget.unit.symbolAr ?? '',
  );
  var _submitted = false;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameFr.dispose();
    _nameAr.dispose();
    _symbolFr.dispose();
    _symbolAr.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (_nameFr.text.trim().isEmpty || _symbolFr.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final updated = await widget.remote.update(
        widget.unit,
        nameFr: _nameFr.text,
        nameAr: _nameAr.text,
        symbolFr: _symbolFr.text,
        symbolAr: _symbolAr.text,
      );
      if (mounted) Navigator.of(context).pop(updated);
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
            Text(l10n.unitEditTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            LtrText(widget.unit.code, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _nameFr,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: l10n.unitNameFr,
                errorText: _submitted && _nameFr.text.trim().isEmpty
                    ? l10n.unitNameRequired
                    : null,
              ),
            ),
            TextField(
              controller: _nameAr,
              maxLength: 50,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: l10n.unitNameAr),
            ),
            TextField(
              controller: _symbolFr,
              maxLength: 12,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l10n.unitSymbolFr,
                errorText: _submitted && _symbolFr.text.trim().isEmpty
                    ? l10n.unitSymbolRequired
                    : null,
              ),
            ),
            TextField(
              controller: _symbolAr,
              maxLength: 12,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: l10n.unitSymbolAr),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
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
