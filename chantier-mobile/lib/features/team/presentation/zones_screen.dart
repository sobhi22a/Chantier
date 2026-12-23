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
import 'package:chantier_mobile/features/team/domain/zone_structure.dart';
import 'package:chantier_mobile/features/team/presentation/task_form_sheet.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/features/team/presentation/zone_duplicate_sheet.dart';
import 'package:chantier_mobile/features/team/presentation/zone_structure_sheet.dart';
import 'package:chantier_mobile/features/team/presentation/zone_team_cubit.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:chantier_mobile/features/zones/domain/zone_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Au-dela de ce nombre de zones, les blocs sont replies a l'ouverture (comme le web).
const int collapseAboveZones = 150;

/// Zones affichees par bloc, puis ajoutees a chaque « Afficher plus ».
const int zonesPerStep = 100;

/// Actions sur les zones (ouvrier, avancement, fin de travail, structure), partagees par l'ecran
/// des zones et l'ecran d'une zone.
class ZoneActions {
  const ZoneActions({
    required this.user,
    required this.remote,
    required this.zones,
    required this.siteId,
  });

  final AuthUser user;
  final TeamRemote remote;
  final ZonesRepository zones;
  final String siteId;

  bool canCreateZones({required bool siteActive}) =>
      siteActive && user.can(Permissions.zonesCreate);

  /// Dupliquer : droit de creation, zone deja connue du serveur (pas en attente d'envoi).
  bool canDuplicate(ZoneRow zone, {required bool siteActive}) =>
      canCreateZones(siteActive: siteActive) &&
      zone.archivedAt == null &&
      !zone.isPending;

  /// Modifier : droit `Zones.Update`, zone deja connue du serveur (pas en attente d'envoi).
  /// La modification se fait en ligne (version du serveur).
  bool canEdit(ZoneRow zone, {required bool siteActive}) =>
      siteActive &&
      user.can(Permissions.zonesUpdate) &&
      zone.archivedAt == null &&
      !zone.isPending;

  /// Supprimer : droit de suppression, et aucun ouvrier sur la zone elle-meme. Le serveur refuse
  /// (`ZONE_UTILISEE`) des qu'une tache ou une demande se rapporte a la zone ou a son contenu.
  bool canDelete(
    ZoneRow zone, {
    required bool siteActive,
    required bool hasWorkers,
  }) =>
      siteActive &&
      user.can(Permissions.zonesDelete) &&
      zone.archivedAt == null &&
      !zone.isPending &&
      !hasWorkers;

  bool canAssign(ZoneRow zone, {required bool siteActive}) =>
      siteActive &&
      zone.archivedAt == null &&
      !zone.isPending &&
      user.can(Permissions.tasksCreate);

  void _toast(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  /// « Creer un bloc » (sans [parent]) ou « Ajouter des sous-zones » sous [parent].
  Future<void> addStructure(
    BuildContext context, {
    ZoneRow? parent,
    String? parentTitle,
  }) async {
    final l10n = AppLocalizations.of(context);
    final created = await showZoneStructureSheet(
      context,
      remote: remote,
      zones: zones,
      siteId: siteId,
      parent: parent,
      parentTitle: parentTitle,
      canCreateRoomType: user.can(Permissions.roomTypesCreate),
    );
    if (created == null || !context.mounted) return;
    _toast(
      context,
      created == 0 ? l10n.structureAlreadyDone : l10n.structureCreated(created),
    );
  }

  /// « Dupliquer » une zone ou un bloc avec tout son contenu.
  Future<void> duplicate(
    BuildContext context,
    ZoneRow zone, {
    required int containedCount,
  }) async {
    final l10n = AppLocalizations.of(context);
    final created = await showZoneDuplicateSheet(
      context,
      remote: remote,
      zones: zones,
      siteId: siteId,
      zone: zone,
      containedCount: containedCount,
    );
    if (created == null || !context.mounted) return;
    _toast(context, l10n.zoneDuplicated(created));
  }

  /// « Supprimer » apres confirmation ; renvoie `true` si la zone a ete supprimee (l'ecran d'une
  /// zone se referme alors).
  Future<bool> delete(
    BuildContext context,
    ZoneRow zone, {
    required int containedCount,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.zoneDeleteTitle),
        content: Text(l10n.zoneDeleteBody(containedCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialog).colorScheme.error,
            ),
            child: Text(l10n.zoneDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    try {
      await remote.deleteZone(siteId, zone.id);
      await zones.removeZoneTree(siteId, zone.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.zoneDeleted)));
      return true;
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error is NetworkApiException || error is TimeoutApiException
                ? l10n.zoneNeedsNetwork
                : apiErrorMessage(l10n, error),
          ),
        ),
      );
      return false;
    }
  }

  Future<void> assign(BuildContext context, ZoneRow zone, double? area) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ZoneTeamCubit>();
    final created = await showTaskFormSheet(
      context,
      remote: remote,
      siteId: siteId,
      initialZoneId: zone.id,
      lockZone: true,
      zones: [
        TaskZoneOption(id: zone.id, label: zoneTitle(l10n, zone), area: area),
      ],
      canBrowseDirectory:
          user.can(Permissions.tiersView) &&
          user.can(Permissions.siteTiersUpdate),
      canCreateWorker: user.can(Permissions.tiersCreate),
      canAssignToSite: user.can(Permissions.siteTiersUpdate),
    );
    if (created != null && context.mounted) {
      _toast(context, l10n.taskCreated);
      await cubit.load();
    }
  }

  Future<void> progress(BuildContext context, ZoneWorkerResponse worker) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ZoneTeamCubit>();
    final value = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (_) => TaskProgressSheet(
        workerName: worker.workerName,
        progress: worker.progress,
      ),
    );
    if (value == null || !context.mounted) return;
    await _run(
      context,
      () => remote.setProgress(siteId, worker.taskId, value),
      l10n.taskProgressSaved,
      cubit,
    );
  }

  Future<void> complete(BuildContext context, ZoneWorkerResponse worker) async {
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

/// Zones du chantier, groupees par bloc, avec les memes informations que la page web : cote,
/// local, surface, ouvriers de chaque zone (metier, quantite, statut, avancement) et les actions
/// « Ajouter un ouvrier », « Avancement », « Terminer ».
///
/// Un bloc peut contenir des etages, qui contiennent des appartements, qui contiennent des
/// chambres : seules les zones de premier niveau sont listees ici, chacune ouvre son contenu.
/// Les zones viennent de la base locale (hors ligne) ; surfaces et ouvriers sont lus en ligne.
class ZonesScreen extends StatelessWidget {
  const ZonesScreen({
    required this.user,
    required this.remote,
    required this.zonesRepository,
    required this.siteId,
    required this.onAddZone,
    required this.onOpenZone,
    required this.onEditZone,
    super.key,
  });

  final AuthUser user;
  final TeamRemote remote;
  final ZonesRepository zonesRepository;
  final String siteId;
  final void Function(SiteRow site) onAddZone;
  final void Function(ZoneRow zone) onOpenZone;

  /// Ouvre « Modifier la zone » ; au retour, les ouvriers et surfaces sont relus.
  final Future<void> Function(ZoneRow zone) onEditZone;

  ZoneActions get _actions => ZoneActions(
    user: user,
    remote: remote,
    zones: zonesRepository,
    siteId: siteId,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = context.watch<SiteDetailCubit>().state;
    final team = context.watch<ZoneTeamCubit>().state;
    final site = detail.site;
    final active = site != null && site.archivedAt == null;
    final canAddZone = _actions.canCreateZones(siteActive: active);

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
              onPressed: () => onAddZone(site!),
              icon: const Icon(Icons.add_location_alt),
              label: Text(l10n.siteNewZone),
            )
          : null,
      body: !detail.loaded
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => context.read<ZoneTeamCubit>().load(),
              child: _list(context, detail, team, active, canAddZone),
            ),
    );
  }

  Widget _list(
    BuildContext context,
    SiteDetailState detail,
    ZoneTeamState team,
    bool active,
    bool canAddZone,
  ) {
    final l10n = AppLocalizations.of(context);
    final tree = ZoneTree(detail.zones);
    final groups = <String, List<ZoneRow>>{};
    for (final zone in tree.roots) {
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
        if (canAddZone)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
              onPressed: () => _actions.addStructure(context),
              icon: const Icon(Icons.apartment),
              label: Text(l10n.structureCreateBlock),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  AppSizes.primaryButtonHeight,
                ),
              ),
            ),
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
            total: entry.value.fold<int>(
              entry.value.length,
              (sum, zone) => sum + tree.descendantCount(zone.id),
            ),
            initiallyOpen: openByDefault,
            buildCard: (zone) => ZoneCard(
              key: ValueKey(zone.id),
              zone: zone,
              area: zone.area?.toDouble() ?? team.areas[zone.id],
              workers: team.workersByZone[zone.id] ?? const [],
              childCount: tree.childCount(zone.id),
              onOpen: () => onOpenZone(zone),
              onEdit: _actions.canEdit(zone, siteActive: active)
                  ? () async {
                      await onEditZone(zone);
                      if (context.mounted) {
                        await context.read<ZoneTeamCubit>().load();
                      }
                    }
                  : null,
              onDuplicate: _actions.canDuplicate(zone, siteActive: active)
                  ? () => _actions.duplicate(
                      context,
                      zone,
                      containedCount: tree.descendantCount(zone.id),
                    )
                  : null,
              onDelete:
                  _actions.canDelete(
                    zone,
                    siteActive: active,
                    hasWorkers:
                        (team.workersByZone[zone.id] ?? const []).isNotEmpty,
                  )
                  ? () => _actions.delete(
                      context,
                      zone,
                      containedCount: tree.descendantCount(zone.id),
                    )
                  : null,
              onAssign: _actions.canAssign(zone, siteActive: active)
                  ? () => _actions.assign(
                      context,
                      zone,
                      zone.area?.toDouble() ?? team.areas[zone.id],
                    )
                  : null,
              onProgress: user.can(Permissions.tasksUpdate)
                  ? (worker) => _actions.progress(context, worker)
                  : null,
              onComplete: user.can(Permissions.tasksUpdate)
                  ? (worker) => _actions.complete(context, worker)
                  : null,
            ),
          ),
      ],
    );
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
    required this.total,
    required this.initiallyOpen,
    required this.buildCard,
    super.key,
  });

  final String block;
  final List<ZoneRow> zones;

  /// Zones du bloc, sous-zones comprises.
  final int total;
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
          subtitle: Text(l10n.zoneBlockCount(widget.total)),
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
    this.childCount = 0,
    this.onOpen,
    this.onAssign,
    this.onEdit,
    this.onDuplicate,
    this.onDelete,
    this.onProgress,
    this.onComplete,
    super.key,
  });

  final ZoneRow zone;
  final double? area;
  final List<ZoneWorkerResponse> workers;

  /// Sous-zones directes ; si elle en contient, la carte ouvre son contenu (`onOpen`).
  final int childCount;
  final VoidCallback? onOpen;
  final VoidCallback? onAssign;

  /// Boutons presents seulement si l'utilisateur en a le droit (jamais grises).
  final VoidCallback? onEdit;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;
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
      decoration: BoxDecoration(
        color: archived ? AppColors.surfaceContainer : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.steel),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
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
                  if (onOpen != null) const Icon(Icons.chevron_right),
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
                  if (childCount > 0)
                    _Pill(
                      icon: Icons.account_tree,
                      text: l10n.zoneChildCount(childCount),
                    ),
                  if (zone.isPending)
                    _Pill(icon: Icons.schedule, text: l10n.zonePendingBadge),
                  if (archived)
                    _Pill(
                      icon: Icons.inventory_2,
                      text: l10n.zoneArchivedBadge,
                    ),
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
              if (onEdit != null || onDuplicate != null || onDelete != null)
                ZoneManageButtons(
                  onEdit: onEdit,
                  onDuplicate: onDuplicate,
                  onDelete: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Modifier », « Dupliquer » et « Supprimer » : boutons de la hauteur d'un doigt ganté.
class ZoneManageButtons extends StatelessWidget {
  const ZoneManageButtons({
    this.onEdit,
    this.onDuplicate,
    this.onDelete,
    super.key,
  });

  final VoidCallback? onEdit;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          if (onEdit != null)
            TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.zoneEdit),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppSizes.minTapTarget),
              ),
            ),
          if (onDuplicate != null)
            TextButton.icon(
              onPressed: onDuplicate,
              icon: const Icon(Icons.copy_all),
              label: Text(l10n.zoneDuplicate),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppSizes.minTapTarget),
              ),
            ),
          if (onDelete != null)
            TextButton.icon(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.zoneDelete),
              style: TextButton.styleFrom(
                foregroundColor: error,
                minimumSize: const Size(0, AppSizes.minTapTarget),
              ),
            ),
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

/// Avancement en % : curseur par pas de 5, gros chiffre, un seul bouton. Renvoie le pourcentage.
class TaskProgressSheet extends StatefulWidget {
  const TaskProgressSheet({
    required this.workerName,
    required this.progress,
    super.key,
  });

  final String workerName;
  final int progress;

  @override
  State<TaskProgressSheet> createState() => _TaskProgressSheetState();
}

class _TaskProgressSheetState extends State<TaskProgressSheet> {
  late double _value = widget.progress.toDouble();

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
            Formatters.isolateName(widget.workerName),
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
