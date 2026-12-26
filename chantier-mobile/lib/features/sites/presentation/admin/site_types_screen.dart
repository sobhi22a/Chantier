import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart' as api;
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/sites/data/sites_admin_remote.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Types d'ouvrage (administration), **en ligne** : ajouter, renommer, desactiver ou reactiver,
/// supprimer un type que plus aucun chantier n'utilise. Droits `SiteTypes.Create/Update/Delete`.
class SiteTypesScreen extends StatefulWidget {
  const SiteTypesScreen({
    required this.remote,
    required this.canCreate,
    required this.canUpdate,
    required this.canDelete,
    super.key,
  });

  final SitesAdminRemote remote;
  final bool canCreate;
  final bool canUpdate;
  final bool canDelete;

  @override
  State<SiteTypesScreen> createState() => _SiteTypesScreenState();
}

class _SiteTypesScreenState extends State<SiteTypesScreen> {
  List<api.SiteTypeResponse> _types = const [];
  ApiException? _loadError;
  String? _error;
  var _loading = true;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  String _message(ApiException error) {
    final l10n = AppLocalizations.of(context);
    return error is NetworkApiException || error is TimeoutApiException
        ? l10n.siteFormOnline
        : apiErrorMessage(l10n, error);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final types = await widget.remote.siteTypes(includeInactive: true);
      if (!mounted) return;
      setState(() {
        _types = types;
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

  Future<void> _act(Future<void> Function() action, {String? done}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      final types = await widget.remote.siteTypes(includeInactive: true);
      if (!mounted) return;
      setState(() => _types = types);
      if (done != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(done)));
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(api.SiteTypeResponse? type) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _TypeSheet(remote: widget.remote, type: type),
    );
    if (saved ?? false) {
      await _act(() async {}, done: l10n.siteTypesSaved);
    }
  }

  Future<void> _delete(api.SiteTypeResponse type) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.siteTypesDelete),
        content: Text(l10n.siteTypesDeleteMessage(type.nameFr)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.siteTypesDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _act(
      () => widget.remote.deleteSiteType(type.id),
      done: l10n.siteTypesDeleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(l10n.siteTypesTitle)),
      floatingActionButton: widget.canCreate
          ? FloatingActionButton.extended(
              onPressed: () => _edit(null),
              icon: const Icon(Icons.add),
              label: Text(l10n.siteTypesNew),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_message(_loadError!), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: Text(l10n.actionRetry),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.screenPadding,
                AppSizes.screenPadding,
                96,
              ),
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                if (_types.isEmpty) Text(l10n.siteTypesEmpty),
                for (final type in _types)
                  Card(
                    key: ValueKey(type.id),
                    child: ListTile(
                      title: Text(
                        arabic && (type.nameAr ?? '').isNotEmpty
                            ? type.nameAr!
                            : type.nameFr,
                      ),
                      subtitle: Text(
                        [
                          if (type.isSystem) l10n.siteTypesSystem,
                          if (!type.isActive) l10n.siteTypesInactive,
                        ].join(' · '),
                      ),
                      trailing: PopupMenuButton<String>(
                        enabled: !_busy,
                        onSelected: (action) {
                          switch (action) {
                            case 'edit':
                              unawaited(_edit(type));
                            case 'toggle':
                              unawaited(
                                _act(
                                  () => type.isActive
                                      ? widget.remote.deactivateSiteType(
                                          type.id,
                                        )
                                      : widget.remote.activateSiteType(type.id),
                                ),
                              );
                            case 'delete':
                              unawaited(_delete(type));
                          }
                        },
                        itemBuilder: (context) => [
                          if (widget.canUpdate)
                            PopupMenuItem(
                              value: 'edit',
                              child: Text(l10n.siteTypesEditTitle),
                            ),
                          if (widget.canUpdate)
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(
                                type.isActive
                                    ? l10n.siteTypesDeactivate
                                    : l10n.siteTypesActivate,
                              ),
                            ),
                          if (widget.canDelete && !type.isSystem)
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(l10n.siteTypesDelete),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _TypeSheet extends StatefulWidget {
  const _TypeSheet({required this.remote, required this.type});

  final SitesAdminRemote remote;
  final api.SiteTypeResponse? type;

  @override
  State<_TypeSheet> createState() => _TypeSheetState();
}

class _TypeSheetState extends State<_TypeSheet> {
  late final _nameFr = TextEditingController(text: widget.type?.nameFr ?? '');
  late final _nameAr = TextEditingController(text: widget.type?.nameAr ?? '');
  var _saving = false;
  var _submitted = false;
  String? _error;

  @override
  void dispose() {
    _nameFr.dispose();
    _nameAr.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _submitted = true);
    if (_nameFr.text.trim().isEmpty || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final type = widget.type;
      if (type == null) {
        await widget.remote.createSiteType(
          nameFr: _nameFr.text,
          nameAr: _nameAr.text,
        );
      } else {
        await widget.remote.updateSiteType(
          type.id,
          version: type.version,
          nameFr: _nameFr.text,
          nameAr: _nameAr.text,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is NetworkApiException || error is TimeoutApiException
            ? l10n.siteFormOnline
            : apiErrorMessage(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        0,
        AppSizes.screenPadding,
        MediaQuery.viewInsetsOf(context).bottom + AppSizes.screenPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.type == null ? l10n.siteTypesNew : l10n.siteTypesEditTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameFr,
            maxLength: 50,
            decoration: InputDecoration(
              labelText: l10n.siteTypesNameFr,
              errorText: _submitted && _nameFr.text.trim().isEmpty
                  ? l10n.siteTypesNameRequired
                  : null,
            ),
          ),
          TextField(
            controller: _nameAr,
            maxLength: 50,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(labelText: l10n.siteTypesNameAr),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
            child: Text(l10n.siteFormSave),
          ),
        ],
      ),
    );
  }
}
