import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart' as api;
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/sites/data/sites_admin_remote.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Personnes affectees a un chantier (US-SOCLE-005), **en ligne** : affecter ou retirer un compte
/// (`SiteMembers.Update`) ; la recherche de comptes demande `Users.View`. Sans ce dernier droit,
/// seul le retrait reste possible, comme sur le web.
class SiteMembersScreen extends StatefulWidget {
  const SiteMembersScreen({
    required this.remote,
    required this.siteId,
    required this.canPick,
    this.archived = false,
    super.key,
  });

  final SitesAdminRemote remote;
  final String siteId;

  /// Avec `Users.View` : la liste des comptes a affecter est proposee.
  final bool canPick;
  final bool archived;

  @override
  State<SiteMembersScreen> createState() => _SiteMembersScreenState();
}

class _SiteMembersScreenState extends State<SiteMembersScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<api.SiteMemberResponse> _members = const [];
  List<api.UserResponse> _users = const [];
  ApiException? _loadError;
  String? _error;
  var _loading = true;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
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
      final results = await Future.wait<Object?>([
        widget.remote.members(widget.siteId),
        if (widget.canPick) widget.remote.activeUsers(query: _search.text),
      ]);
      if (!mounted) return;
      setState(() {
        _members = results[0]! as List<api.SiteMemberResponse>;
        if (widget.canPick) _users = results[1]! as List<api.UserResponse>;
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

  void _searchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final users = await widget.remote.activeUsers(query: _search.text);
        if (mounted) setState(() => _users = users);
      } on ApiException catch (error) {
        if (mounted) setState(() => _error = _message(error));
      }
    });
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      final members = await widget.remote.members(widget.siteId);
      if (!mounted) return;
      setState(() => _members = members);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(api.SiteMemberResponse member) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.siteMembersRemoveTitle),
        content: Text(
          l10n.siteMembersRemoveMessage(
            Formatters.isolateName(member.fullName),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.siteMembersRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => widget.remote.removeMember(widget.siteId, member.userId),
      l10n.siteMembersRemoved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final assigned = {for (final member in _members) member.userId};
    final candidates = [
      for (final user in _users)
        if (!assigned.contains(user.id)) user,
    ];
    final canEdit = !widget.archived;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.siteMembersManageTitle)),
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
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                if (_members.isEmpty) Text(l10n.siteMembersNone),
                for (final member in _members)
                  ListTile(
                    key: ValueKey(member.userId),
                    contentPadding: EdgeInsets.zero,
                    title: Text(Formatters.isolateName(member.fullName)),
                    subtitle: Text(roleLabel(l10n, member.role)),
                    trailing: canEdit
                        ? IconButton(
                            tooltip: l10n.siteMembersRemove,
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: _busy ? null : () => _remove(member),
                          )
                        : null,
                  ),
                if (canEdit && widget.canPick) ...[
                  const SizedBox(height: 24),
                  Text(l10n.siteMembersAdd, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _search,
                    onChanged: _searchChanged,
                    decoration: InputDecoration(
                      labelText: l10n.siteMembersSearch,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  if (candidates.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(l10n.siteMembersNoneToAdd),
                    ),
                  for (final user in candidates)
                    ListTile(
                      key: ValueKey('add-${user.id}'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(Formatters.isolateName(user.fullName)),
                      subtitle: Text(roleLabel(l10n, user.role)),
                      trailing: IconButton(
                        tooltip: l10n.siteMembersAdd,
                        icon: const Icon(Icons.person_add_alt_1_outlined),
                        onPressed: _busy
                            ? null
                            : () => _run(
                                () => widget.remote.assignMember(
                                  widget.siteId,
                                  user.id,
                                ),
                                l10n.siteMembersAssigned,
                              ),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}
