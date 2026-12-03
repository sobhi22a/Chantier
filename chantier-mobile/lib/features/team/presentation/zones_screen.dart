import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/theme/terrain_styles.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/sites/presentation/site_detail_cubit.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/assign_worker_sheet.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/features/team/presentation/zone_team_cubit.dart';
import 'package:chantier_mobile/features/zones/domain/zone_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Au-dela de ce nombre de zones, les blocs sont replies a l'ouverture (comme le web).
const int collapseAboveZones = 150;

/// Zones affichees par bloc, puis ajoutees a chaque « Afficher plus ».
const int zonesPerStep = 100;

/// Zones du chantier, groupees par bloc, avec les memes informations que la page web : cote,
/// local, surface, ouvriers de chaque zone (metier, quantite, statut, avancement) et les actions
/// « Ajouter un ouvrier », « Avancement », « Terminer ».
///
/// Les zones viennent de la base locale (hors ligne) ; surfaces et ouvriers sont lus en ligne.
class ZonesScreen extends StatelessWidget {
  const ZonesScreen({
    required this.user,
    required this.remote,
    required this.siteId,
    required this.onAddZone,
    super.key,
  });

  final AuthUser user;
  final TeamRemote remote;
  final String siteId;
  final void Function(SiteRow site) onAddZone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = context.watch<SiteDetailCubit>().state;
    final team = context.watch<ZoneTeamCubit>().state;
    final site = detail.site;
    final active = site != null && site.archivedAt == null;
    final canAddZone = active && user.can(Permissions.zonesCreate);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.siteZonesTitle),
        actions: [
          IconButton(
            tooltip: l10n.actionRefresh,
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ZoneTeamCubit>().load(),
          ),
        ],
      ),
      floatingActionButton: canAddZone
          ? FloatingActionButton.extended(
              onPressed: () => onAddZone(site),
              icon: const Icon(Icons.add_location_alt),
              label: Text(l10n.siteNewZone),
            )
          : null,
      body: !detail.loaded
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => context.read<ZoneTeamCubit>().load(),
              child: _list(context, detail, team, active),
            ),
    );
  }

  Widget _list(
    BuildContext context,
    SiteDetailState detail,
    ZoneTeamState team,
    bool active,
  ) {
    final l10n = AppLocalizations.of(context);
    final groups = <String, List<ZoneRow>>{};
    for (final zone in detail.zones) {
      groups.putIfAbsent(zone.block, () => []).add(zone);
    }
    final openByDefault = detail.zones.length <= collapseAboveZones;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        AppSizes.screenPadding,
        AppSizes.screenPadding,
        96,
      ),
      children: [
        if (team.error != null)
          _OfflineBanner(
            text:
                team.error is NetworkApiException ||
                    team.error is TimeoutApiException
                ? l10n.teamOnlineOnly
                : apiErrorMessage(l10n, team.error!),
          ),
        if (detail.zones.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              l10n.siteNoZones,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        for (final entry in groups.entries)
          _BlockSection(
            key: ValueKey('block-${entry.key}'),
            block: entry.key,
            zones: entry.value,
            initiallyOpen: openByDefault,
            buildCard: (zone) => ZoneCard(
              key: ValueKey(zone.id),
              zone: zone,
              area: team.areas[zone.id],
              workers: team.workersByZone[zone.id] ?? const [],
              onAssign:
                  active &&
                      zone.archivedAt == null &&
                      !zone.isPending &&
                      user.can(Permissions.tasksCreate)
                  ? () => _assign(context, zone, team.areas[zone.id])
                  : null,
              onProgress: user.can(Permissions.tasksUpdate)
                  ? (worker) => _progress(context, worker)
                  : null,
              onComplete: user.can(Permissions.tasksUpdate)
                  ? (worker) => _complete(context, worker)
                  : null,
            ),
          ),
      ],
    );
  }

  void _toast(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _assign(BuildContext context, ZoneRow zone, double? area) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ZoneTeamCubit>();
    final created = await showAssignWorkerSheet(
      context,
      remote: remote,
      siteId: siteId,
      zoneId: zone.id,
      zoneTitle: zoneTitle(l10n, zone),
      area: area,
      canBrowseDirectory:
          user.can(Permissions.tiersView) &&
          user.can(Permissions.siteTiersUpdate),
      canCreateWorker: user.can(Permissions.tiersCreate),
      canAssignToSite: user.can(Permissions.siteTiersUpdate),
    );
    if (created == true && context.mounted) {
      _toast(context, l10n.taskCreated);
      await cubit.load();
    }
  }

  Future<void> _progress(
    BuildContext context,
    ZoneWorkerResponse worker,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ZoneTeamCubit>();
    final value = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (_) => _ProgressSheet(worker: worker),
    );
    if (value == null || !context.mounted) return;
    await _run(
      context,
      () => remote.setProgress(siteId, worker.taskId, value),
      l10n.taskProgressSaved,
      cubit,
    );
  }

  Future<void> _complete(
    BuildContext context,
    ZoneWorkerResponse worker,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ZoneTeamCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.taskCompleteTitle),
        content: Text(l10n.taskCompleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l10n.taskCompleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final now = DateTime.now();
    await _run(
      context,
      () => remote.complete(
        siteId,
        worker.taskId,
        DateTime(now.year, now.month, now.day),
      ),
      l10n.taskCompleted,
      cubit,
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String success,
    ZoneTeamCubit cubit,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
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
}

/// Titre texte d'une zone (pour les feuilles et les lecteurs d'ecran) : `+3,40 m · Classe 02`.
String zoneTitle(AppLocalizations l10n, ZoneRow zone) {
  final elevation = zone.elevation;
  final room = roomLabelText(l10n, zone);
  final text = [
    if (elevation != null) Formatters.isolateLtr(elevationWithUnit(elevation)),
    ?room,
  ].join(' · ');
  return text.isEmpty ? l10n.zoneWholeBlock : text;
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.text});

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

/// Un bloc replie ou deplie ; ses zones par tranches de [zonesPerStep].
class _BlockSection extends StatefulWidget {
  const _BlockSection({
    required this.block,
    required this.zones,
    required this.initiallyOpen,
    required this.buildCard,
    super.key,
  });

  final String block;
  final List<ZoneRow> zones;
  final bool initiallyOpen;
  final Widget Function(ZoneRow zone) buildCard;

  @override
  State<_BlockSection> createState() => _BlockSectionState();
}

class _BlockSectionState extends State<_BlockSection> {
  var _shown = zonesPerStep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final visible = widget.zones.take(_shown).toList();
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: widget.initiallyOpen,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: LtrText(widget.block, style: context.keyValueStyle),
          subtitle: Text(l10n.zoneBlockCount(widget.zones.length)),
          children: [
            for (final zone in visible) widget.buildCard(zone),
            if (widget.zones.length > _shown)
              OutlinedButton(
                onPressed: () => setState(() => _shown += zonesPerStep),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.minTapTarget),
                ),
                child: Text(l10n.zoneShowMore),
              ),
          ],
        ),
      ),
    );
  }
}

/// Carte d'une zone : cote en pastille, local, surface, ouvriers et actions.
class ZoneCard extends StatelessWidget {
  const ZoneCard({
    required this.zone,
    required this.area,
    required this.workers,
    this.onAssign,
    this.onProgress,
    this.onComplete,
    super.key,
  });

  final ZoneRow zone;
  final double? area;
  final List<ZoneWorkerResponse> workers;
  final VoidCallback? onAssign;
  final void Function(ZoneWorkerResponse worker)? onProgress;
  final void Function(ZoneWorkerResponse worker)? onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final elevation = zone.elevation;
    final room = roomLabelText(l10n, zone);
    final archived = zone.archivedAt != null;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: archived ? AppColors.surfaceContainer : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.steel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (elevation != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: LtrText(
                    elevationWithUnit(elevation),
                    style: context.keyValueStyle.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              Text(
                room ?? (elevation == null ? l10n.zoneWholeBlock : ''),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (area != null)
                _Pill(
                  icon: Icons.square_foot,
                  text: quantityText(l10n, area!, MeasureUnit.m2),
                ),
              if (zone.isPending)
                _Pill(icon: Icons.schedule, text: l10n.zonePendingBadge),
              if (archived)
                _Pill(icon: Icons.inventory_2, text: l10n.zoneArchivedBadge),
            ],
          ),
          for (final worker in workers)
            _WorkerRow(
              key: ValueKey(worker.taskId),
              worker: worker,
              onProgress: onProgress,
              onComplete: onComplete,
            ),
          if (onAssign != null) ...[
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onAssign,
              icon: const Icon(Icons.person_add),
              label: Text(l10n.zoneAssignWorker),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  AppSizes.primaryButtonHeight,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.labelLarge),
      ],
    ),
  );
}

class _WorkerRow extends StatelessWidget {
  const _WorkerRow({
    required this.worker,
    required this.onProgress,
    required this.onComplete,
    super.key,
  });

  final ZoneWorkerResponse worker;
  final void Function(ZoneWorkerResponse worker)? onProgress;
  final void Function(ZoneWorkerResponse worker)? onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final open =
        worker.status == WorkTaskStatus.planned ||
        worker.status == WorkTaskStatus.inProgress;
    final trade = tradeName(language, worker.tradeNameFr, worker.tradeNameAr);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppSizes.radius - 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.engineering, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  Formatters.isolateName(worker.workerName),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              trade,
              quantityText(l10n, worker.quantity.value, worker.quantity.unit),
              taskStatusLabel(l10n, worker.status),
              if (worker.status == WorkTaskStatus.inProgress)
                Formatters.isolateLtr('${worker.progress} %'),
            ].join(' · '),
            style: theme.textTheme.bodyMedium,
          ),
          if (worker.status == WorkTaskStatus.inProgress) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: worker.progress / 100,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
          if (open && (onProgress != null || onComplete != null))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  if (onProgress != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => onProgress!(worker),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            AppSizes.minTapTarget,
                          ),
                        ),
                        child: Text(l10n.taskProgressAction),
                      ),
                    ),
                  if (onProgress != null && onComplete != null)
                    const SizedBox(width: 8),
                  if (onComplete != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => onComplete!(worker),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            AppSizes.minTapTarget,
                          ),
                        ),
                        child: Text(l10n.taskCompleteAction),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Avancement en % : curseur par pas de 5, gros chiffre, un seul bouton.
class _ProgressSheet extends StatefulWidget {
  const _ProgressSheet({required this.worker});

  final ZoneWorkerResponse worker;

  @override
  State<_ProgressSheet> createState() => _ProgressSheetState();
}

class _ProgressSheetState extends State<_ProgressSheet> {
  late double _value = widget.worker.progress.toDouble();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        0,
        AppSizes.screenPadding,
        AppSizes.screenPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.taskProgressTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            Formatters.isolateName(widget.worker.workerName),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Center(
            child: LtrText(
              '${_value.round()} %',
              style: context.keyValueStyle.copyWith(fontSize: 32),
            ),
          ),
          Slider(
            value: _value,
            max: 100,
            divisions: 20,
            label: '${_value.round()} %',
            onChanged: (value) => setState(() => _value = value),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_value.round()),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
            child: Text(l10n.teamSave),
          ),
        ],
      ),
    );
  }
}
