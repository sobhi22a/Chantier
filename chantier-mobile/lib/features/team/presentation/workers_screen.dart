import 'dart:async';

import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/core/widgets/phone_call_button.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/materials/data/supplier_contact.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/new_worker_sheet.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/features/team/presentation/workers_cubit.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ouvriers du chantier : ceux deja affectes, ceux que l'on peut recruter (annuaire) et la
/// creation d'un nouvel ouvrier. En ligne seulement.
class WorkersScreen extends StatefulWidget {
  const WorkersScreen({
    required this.user,
    required this.remote,
    required this.siteId,
    required this.dialer,
    super.key,
  });

  final AuthUser user;
  final TeamRemote remote;
  final String siteId;

  /// Appel d'un ouvrier (`tel:` par `url_launcher`).
  final PhoneDialer dialer;

  @override
  State<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends State<WorkersScreen> {
  Timer? _debounce;

  bool get _canEditSite => widget.user.can(Permissions.siteTiersUpdate);
  bool get _canEditWorker => widget.user.can(Permissions.tiersUpdate);

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => context.read<WorkersCubit>().search(value),
    );
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<WorkersCubit>();
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(success)));
      await cubit.load();
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(l10n, error))),
      );
    }
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<WorkersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final tier = await showNewWorkerSheet(
      context,
      remote: widget.remote,
      siteId: widget.siteId,
      canAssignToSite: _canEditSite,
    );
    if (tier == null) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.workerCreated)));
    await cubit.load();
  }

  Future<void> _edit(String tierId) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<WorkersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final tier = await showEditWorkerSheet(
      context,
      remote: widget.remote,
      tierId: tierId,
    );
    if (tier == null) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.workerUpdated)));
    await cubit.load();
  }

  Future<void> _remove(String tierId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.workerRemove),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l10n.workerRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => widget.remote.removeFromSite(widget.siteId, tierId),
      l10n.workerRemoved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final state = context.watch<WorkersCubit>().state;
    final canCreate = widget.user.can(Permissions.tiersCreate);
    final canBrowse = context.read<WorkersCubit>().canBrowseDirectory;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.workersTitle)),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: _create,
              icon: const Icon(Icons.person_add),
              label: Text(l10n.workerNew),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => context.read<WorkersCubit>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            AppSizes.screenPadding,
            AppSizes.screenPadding,
            96,
          ),
          children: [
            if (state.error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_off, color: AppColors.warning),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.error is NetworkApiException ||
                                state.error is TimeoutApiException
                            ? l10n.teamNeedsNetwork
                            : apiErrorMessage(l10n, state.error!),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (state.loading && state.siteWorkers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            Text(l10n.workersOnSite, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            if (!state.loading && state.siteWorkers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.workersNone),
              ),
            for (final worker in state.siteWorkers)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.engineering, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Formatters.isolateName(worker.fullName),
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              [
                                for (final trade in worker.trades)
                                  tradeName(
                                    language,
                                    trade.nameFr,
                                    trade.nameAr,
                                  ),
                              ].join(' · '),
                              style: theme.textTheme.bodyMedium,
                            ),
                            if (worker.phone != null)
                              LtrText(
                                worker.phone!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (worker.phone != null &&
                          worker.phone!.trim().isNotEmpty)
                        PhoneCallButton(
                          phone: worker.phone!,
                          name: worker.fullName,
                          dialer: widget.dialer,
                        ),
                      if (_canEditWorker)
                        IconButton(
                          tooltip: l10n.workerEdit,
                          icon: const Icon(Icons.edit),
                          onPressed: () => _edit(worker.tierId),
                        ),
                      if (_canEditSite)
                        IconButton(
                          tooltip: l10n.workerRemove,
                          icon: const Icon(Icons.person_remove),
                          onPressed: () => _remove(worker.tierId),
                        ),
                    ],
                  ),
                ),
              ),
            if (canBrowse) ...[
              const SizedBox(height: 24),
              Text(l10n.workersToRecruit, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              TextField(
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.workersSearchHint,
                ),
                onChanged: _onSearch,
              ),
              const SizedBox(height: 8),
              if (!state.loading && state.directory.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l10n.workersNoneToRecruit),
                ),
              for (final tier in state.directory)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.person_outline, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Formatters.isolateName(tier.fullName),
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                [
                                  for (final trade in tier.trades)
                                    tradeName(
                                      language,
                                      trade.nameFr,
                                      trade.nameAr,
                                    ),
                                ].join(' · '),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        if (_canEditWorker)
                          IconButton(
                            tooltip: l10n.workerEdit,
                            icon: const Icon(Icons.edit),
                            onPressed: () => _edit(tier.id),
                          ),
                        if (_canEditSite)
                          FilledButton.tonal(
                            onPressed: () => _run(
                              () => widget.remote.assignToSite(
                                widget.siteId,
                                tier.id,
                              ),
                              l10n.workerRecruited,
                            ),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(
                                AppSizes.minTapTarget,
                                AppSizes.minTapTarget,
                              ),
                            ),
                            child: Text(l10n.workerRecruit),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
