import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/core/widgets/phone_call_button.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/materials/data/supplier_contact.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/text_prompt_dialog.dart';
import 'package:chantier_mobile/features/sites/presentation/site_detail_cubit.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/task_form_sheet.dart';
import 'package:chantier_mobile/features/team/presentation/tasks_cubit.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/features/team/presentation/work_report_view.dart';
import 'package:chantier_mobile/features/team/presentation/zones_screen.dart';
import 'package:chantier_mobile/features/zones/domain/zone_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Actions possibles sur une tache : elles suivent le statut et les droits (le serveur reste juge).
enum TaskAction {
  start,
  progress,
  complete,
  accept,
  edit,
  cancel,
  remove,
  stop,
}

/// Meme logique que le web : demarrer, avancement, terminer, receptionner, modifier, et selon le
/// statut retirer l'ouvrier (a venir), arreter (en cours) ou annuler (terminee). Une tache sur
/// une fiche de paie ne se modifie ni ne s'annule.
List<TaskAction> taskActions(
  WorkTaskStatus status, {
  required bool canUpdate,
  required bool canApprove,
  required bool inPayslip,
}) {
  final open =
      status == WorkTaskStatus.planned || status == WorkTaskStatus.inProgress;
  return [
    if (canUpdate && status == WorkTaskStatus.planned) TaskAction.start,
    if (canUpdate && open) ...[TaskAction.progress, TaskAction.complete],
    if (canApprove && status == WorkTaskStatus.done) TaskAction.accept,
    if (!inPayslip) ...[
      if (canUpdate &&
          status != WorkTaskStatus.accepted &&
          status != WorkTaskStatus.cancelled) ...[
        TaskAction.edit,
        switch (status) {
          WorkTaskStatus.planned => TaskAction.remove,
          WorkTaskStatus.inProgress => TaskAction.stop,
          _ => TaskAction.cancel,
        },
      ],
      if (canApprove && status == WorkTaskStatus.accepted) TaskAction.cancel,
    ],
  ];
}

/// « Tâches et travail » : liste filtrable des taches du chantier avec toutes leurs actions, et
/// le travail realise par ouvrier. En ligne seulement (comme la page web).
class TasksScreen extends StatelessWidget {
  const TasksScreen({
    required this.user,
    required this.remote,
    required this.siteId,
    required this.dialer,
    super.key,
  });

  final AuthUser user;
  final TeamRemote remote;
  final String siteId;
  final PhoneDialer dialer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final site = context.watch<SiteDetailCubit>().state.site;
    final active = site != null && site.archivedAt == null;
    final canCreate = active && user.can(Permissions.tasksCreate);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.tasksTitle),
          actions: [
            IconButton(
              tooltip: l10n.actionRefresh,
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<TasksCubit>().load();
                context.read<WorkReportCubit>().load();
              },
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.tasksTabTasks),
              Tab(text: l10n.tasksTabReport),
            ],
          ),
        ),
        floatingActionButton: canCreate
            ? FloatingActionButton.extended(
                onPressed: () => _create(context),
                icon: const Icon(Icons.add_task),
                label: Text(l10n.taskNew),
              )
            : null,
        body: TabBarView(
          children: [
            _TasksTab(
              user: user,
              remote: remote,
              siteId: siteId,
              dialer: dialer,
              active: active,
            ),
            WorkReportView(dialer: dialer),
          ],
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TasksCubit>();
    final report = context.read<WorkReportCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final zones = _zoneOptions(
      l10n,
      context.read<SiteDetailCubit>().state.zones,
    );
    final count = await showTaskFormSheet(
      context,
      remote: remote,
      siteId: siteId,
      zones: zones,
      canBrowseDirectory:
          user.can(Permissions.tiersView) &&
          user.can(Permissions.siteTiersUpdate),
      canCreateWorker: user.can(Permissions.tiersCreate),
      canAssignToSite: user.can(Permissions.siteTiersUpdate),
    );
    if (count == null) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.taskSaved(count))));
    await cubit.load();
    await report.load();
  }
}

/// Zones proposables pour un travail : celles que le serveur connait (pas en attente d'envoi),
/// avec leur chemin complet et leur superficie.
List<TaskZoneOption> _zoneOptions(AppLocalizations l10n, List<ZoneRow> zones) {
  final byId = {for (final zone in zones) zone.id: zone};
  return [
    for (final zone in zones)
      if (!zone.isPending && zone.archivedAt == null)
        TaskZoneOption(
          id: zone.id,
          label: zoneLabelForDisplay(l10n, zone, byId: byId),
          area: zone.area?.toDouble(),
        ),
  ];
}

class _TasksTab extends StatelessWidget {
  const _TasksTab({
    required this.user,
    required this.remote,
    required this.siteId,
    required this.dialer,
    required this.active,
  });

  final AuthUser user;
  final TeamRemote remote;
  final String siteId;
  final PhoneDialer dialer;
  final bool active;

  bool get _canUpdate => active && user.can(Permissions.tasksUpdate);
  bool get _canApprove => active && user.can(Permissions.tasksApprove);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<TasksCubit>().state;
    final zones = context.watch<SiteDetailCubit>().state.zones;
    final byId = {for (final zone in zones) zone.id: zone};
    final phones = {
      for (final worker in state.workers)
        if ((worker.phone ?? '').trim().isNotEmpty)
          worker.tierId: worker.phone!,
    };
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () => context.read<TasksCubit>().load(),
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
            _Banner(
              text:
                  state.error is NetworkApiException ||
                      state.error is TimeoutApiException
                  ? l10n.taskOnlineOnly
                  : apiErrorMessage(l10n, state.error!),
            ),
          _Filters(
            state: state,
            zones: _zoneOptions(l10n, zones),
            canFilterWorkers: state.workers.isNotEmpty,
          ),
          const SizedBox(height: 8),
          if (state.loading && state.items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!state.loading && state.items.isEmpty && state.error == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                state.filters.isEmpty ? l10n.taskEmpty : l10n.taskNoResults,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          for (final task in state.items)
            _TaskCard(
              key: ValueKey(task.id),
              task: task,
              zoneLabel: _zoneLabel(l10n, task, byId),
              phone: phones[task.tierId],
              dialer: dialer,
              actions: taskActions(
                task.status,
                canUpdate: _canUpdate,
                canApprove: _canApprove,
                inPayslip: task.inPayslip,
              ),
              onAction: (action) => _onAction(context, action, task),
            ),
          if (state.hasMore)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OutlinedButton(
                onPressed: state.loadingMore
                    ? null
                    : () => context.read<TasksCubit>().loadMore(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.minTapTarget),
                ),
                child: state.loadingMore
                    ? const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : Text(l10n.taskLoadMore),
              ),
            ),
        ],
      ),
    );
  }

  /// Chemin complet quand la zone est sur le telephone, sinon libelle du serveur.
  static String _zoneLabel(
    AppLocalizations l10n,
    WorkTaskResponse task,
    Map<String, ZoneRow> byId,
  ) {
    final local = byId[task.zone.zoneId];
    return local == null
        ? taskZoneLabel(l10n, task.zone)
        : zoneLabelForDisplay(l10n, local, byId: byId);
  }

  Future<void> _onAction(
    BuildContext context,
    TaskAction action,
    WorkTaskResponse task,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TasksCubit>();
    final report = context.read<WorkReportCubit>();
    final messenger = ScaffoldMessenger.of(context);

    Future<void> run(Future<void> Function() call, String success) async {
      try {
        await call();
        messenger.showSnackBar(SnackBar(content: Text(success)));
        await cubit.load();
        await report.load();
      } on ApiException catch (error) {
        messenger.showSnackBar(
          SnackBar(content: Text(apiErrorMessage(l10n, error))),
        );
      }
    }

    switch (action) {
      case TaskAction.start:
        await run(() => remote.startTask(siteId, task.id), l10n.taskStarted);
      case TaskAction.progress:
        final value = await showModalBottomSheet<int>(
          context: context,
          showDragHandle: true,
          builder: (_) => TaskProgressSheet(
            workerName: task.workerName,
            progress: task.progress,
          ),
        );
        if (value == null) return;
        await run(
          () => remote.setProgress(siteId, task.id, value),
          l10n.taskProgressSaved,
        );
      case TaskAction.complete:
        final today = DateTime.now();
        final day = DateTime(today.year, today.month, today.day);
        final picked = await showDatePicker(
          context: context,
          initialDate: day,
          firstDate: DateTime(2020),
          lastDate: day,
          helpText: l10n.taskCompleteDateHelp(task.number),
        );
        if (picked == null) return;
        await run(
          () => remote.complete(siteId, task.id, picked),
          l10n.taskCompletedMsg,
        );
      case TaskAction.accept:
        final ok = await _confirm(
          context,
          title: l10n.taskAcceptTitle,
          body: l10n.taskAcceptBody(task.number),
          confirm: l10n.taskActionAccept,
        );
        if (ok != true) return;
        await run(() => remote.acceptTask(siteId, task.id), l10n.taskAccepted);
      case TaskAction.edit:
        final zones = _zoneOptions(
          l10n,
          context.read<SiteDetailCubit>().state.zones,
        );
        if (!zones.any((z) => z.id == task.zone.zoneId)) {
          // Zone archivee : la tache garde la sienne.
          zones.add(
            TaskZoneOption(
              id: task.zone.zoneId,
              label: taskZoneLabel(l10n, task.zone),
              area: task.zone.area,
            ),
          );
        }
        final saved = await showTaskFormSheet(
          context,
          remote: remote,
          siteId: siteId,
          zones: zones,
          task: task,
          canBrowseDirectory:
              user.can(Permissions.tiersView) &&
              user.can(Permissions.siteTiersUpdate),
          canCreateWorker: user.can(Permissions.tiersCreate),
          canAssignToSite: user.can(Permissions.siteTiersUpdate),
        );
        if (saved == null) return;
        messenger.showSnackBar(SnackBar(content: Text(l10n.taskUpdated)));
        await cubit.load();
        await report.load();
      case TaskAction.cancel || TaskAction.stop:
        final stopping = action == TaskAction.stop;
        final reason = await showTextPromptDialog(
          context,
          title: stopping
              ? l10n.taskStopTitle(task.number)
              : l10n.taskCancelTitle(task.number),
          hint: l10n.taskCancelReason,
          confirmLabel: stopping ? l10n.taskActionStop : l10n.taskActionCancel,
          maxLength: 200,
        );
        if (reason == null) return;
        await run(
          () => remote.cancelTask(siteId, task.id, reason),
          l10n.taskCancelled,
        );
      case TaskAction.remove:
        final ok = await _confirm(
          context,
          title: l10n.taskRemoveTitle(Formatters.isolateName(task.workerName)),
          body: l10n.taskRemoveBody(task.number),
          confirm: l10n.taskActionRemove,
          destructive: true,
        );
        if (ok != true) return;
        await run(
          () => remote.cancelTask(siteId, task.id, l10n.taskRemoveReason),
          l10n.taskRemoved,
        );
    }
  }

  static Future<bool?> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required String confirm,
    bool destructive = false,
  }) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(dialog).colorScheme.error,
                  )
                : null,
            child: Text(confirm),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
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
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.warning,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Filtres : statut (pastilles), zone et ouvrier (listes), « Reinitialiser ».
class _Filters extends StatelessWidget {
  const _Filters({
    required this.state,
    required this.zones,
    required this.canFilterWorkers,
  });

  final TasksState state;
  final List<TaskZoneOption> zones;
  final bool canFilterWorkers;

  static const _statuses = [
    WorkTaskStatus.planned,
    WorkTaskStatus.inProgress,
    WorkTaskStatus.done,
    WorkTaskStatus.accepted,
    WorkTaskStatus.cancelled,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TasksCubit>();
    final filters = state.filters;
    TaskZoneOption? zone;
    for (final option in zones) {
      if (option.id == filters.zoneId) zone = option;
    }
    SiteTierResponse? worker;
    for (final candidate in state.workers) {
      if (candidate.tierId == filters.tierId) worker = candidate;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l10n.taskFilterAllStatuses),
                selected: filters.status == null,
                onSelected: (_) =>
                    cubit.load(filters: filters.withStatus(null)),
              ),
              for (final status in _statuses) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(taskStatusLabel(l10n, status)),
                  selected: filters.status == status,
                  onSelected: (_) =>
                      cubit.load(filters: filters.withStatus(status)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            InputChip(
              avatar: const Icon(Icons.grid_view, size: 18),
              label: Text(
                zone?.label ?? l10n.taskFilterAllZones,
                overflow: TextOverflow.ellipsis,
              ),
              selected: filters.zoneId != null,
              onPressed: () async {
                final chosen = await showTaskZonePicker(
                  context,
                  zones: zones,
                  selected: [?filters.zoneId],
                  single: true,
                );
                if (chosen == null || chosen.isEmpty) return;
                await cubit.load(filters: filters.withZone(chosen.first));
              },
              onDeleted: filters.zoneId == null
                  ? null
                  : () => cubit.load(filters: filters.withZone(null)),
            ),
            if (canFilterWorkers)
              InputChip(
                avatar: const Icon(Icons.engineering, size: 18),
                label: Text(
                  worker == null
                      ? l10n.taskFilterAllWorkers
                      : Formatters.isolateName(worker.fullName),
                  overflow: TextOverflow.ellipsis,
                ),
                selected: filters.tierId != null,
                onPressed: () async {
                  final chosen = await showModalBottomSheet<String>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => _WorkerFilterSheet(workers: state.workers),
                  );
                  if (chosen == null) return;
                  await cubit.load(filters: filters.withWorker(chosen));
                },
                onDeleted: filters.tierId == null
                    ? null
                    : () => cubit.load(filters: filters.withWorker(null)),
              ),
            if (!filters.isEmpty)
              TextButton(
                onPressed: () => cubit.load(filters: const TaskFilters()),
                child: Text(l10n.taskFiltersReset),
              ),
          ],
        ),
      ],
    );
  }
}

class _WorkerFilterSheet extends StatelessWidget {
  const _WorkerFilterSheet({required this.workers});

  final List<SiteTierResponse> workers;

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    children: [
      for (final worker in workers)
        ListTile(
          minTileHeight: AppSizes.primaryButtonHeight,
          leading: const Icon(Icons.engineering),
          title: Text(Formatters.isolateName(worker.fullName)),
          onTap: () => Navigator.of(context).pop(worker.tierId),
        ),
    ],
  );
}

Color _statusColor(WorkTaskStatus status) => switch (status) {
  WorkTaskStatus.planned => AppColors.onSurfaceVariant,
  WorkTaskStatus.inProgress => AppColors.primary,
  WorkTaskStatus.done => AppColors.success,
  WorkTaskStatus.accepted => AppColors.success,
  WorkTaskStatus.cancelled => AppColors.error,
  WorkTaskStatus.$unknown => AppColors.onSurfaceVariant,
};

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.zoneLabel,
    required this.phone,
    required this.dialer,
    required this.actions,
    required this.onAction,
    super.key,
  });

  final WorkTaskResponse task;
  final String zoneLabel;
  final String? phone;
  final PhoneDialer dialer;
  final List<TaskAction> actions;
  final void Function(TaskAction action) onAction;

  String _label(AppLocalizations l10n, TaskAction action) => switch (action) {
    TaskAction.start => l10n.taskActionStart,
    TaskAction.progress => l10n.taskProgressAction,
    TaskAction.complete => l10n.taskCompleteAction,
    TaskAction.accept => l10n.taskActionAccept,
    TaskAction.edit => l10n.taskActionEdit,
    TaskAction.cancel => l10n.taskActionCancel,
    TaskAction.remove => l10n.taskActionRemove,
    TaskAction.stop => l10n.taskActionStop,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final color = _statusColor(task.status);
    final date = task.completedOn != null
        ? l10n.taskDoneOn(
            Formatters.isolateLtr(Formatters.date(task.completedOn!)),
          )
        : l10n.taskPlannedOn(
            Formatters.isolateLtr(Formatters.date(task.plannedDate)),
          );
    final destructive = {TaskAction.cancel, TaskAction.remove, TaskAction.stop};
    final error = theme.colorScheme.error;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: task.status == WorkTaskStatus.cancelled
            ? AppColors.surfaceContainer
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.steel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LtrText(
                task.number,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color),
                ),
                child: Text(
                  taskStatusLabel(l10n, task.status),
                  style: theme.textTheme.labelLarge?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(zoneLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.engineering, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  Formatters.isolateName(task.workerName),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (phone != null)
                PhoneCallButton(
                  phone: phone!,
                  name: task.workerName,
                  dialer: dialer,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              tradeName(language, task.tradeNameFr, task.tradeNameAr),
              quantityText(l10n, task.quantity.value, task.quantity.unit),
              date,
            ].join(' · '),
            style: theme.textTheme.bodyMedium,
          ),
          if (task.status == WorkTaskStatus.inProgress) ...[
            const SizedBox(height: 8),
            Text(
              Formatters.isolateLtr('${task.progress} %'),
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: task.progress / 100,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
          if (task.paidPercent > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                task.paidPercent == 100
                    ? l10n.taskPaid
                    : l10n.taskPaidPartial(task.paidPercent),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: task.paidPercent == 100
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ),
            )
          else if (task.inPayslip)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l10n.taskInPayslip, style: theme.textTheme.bodySmall),
            ),
          if ((task.cancelReason ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(task.cancelReason!, style: theme.textTheme.bodySmall),
            ),
          if ((task.note ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(task.note!, style: theme.textTheme.bodySmall),
            ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final action in actions)
                  OutlinedButton(
                    onPressed: () => onAction(action),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppSizes.minTapTarget),
                      foregroundColor: destructive.contains(action)
                          ? error
                          : null,
                    ),
                    child: Text(_label(l10n, action)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
