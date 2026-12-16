import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/sites/presentation/site_detail_cubit.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/domain/zone_structure.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/features/team/presentation/zone_team_cubit.dart';
import 'package:chantier_mobile/features/team/presentation/zones_screen.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:chantier_mobile/features/zones/domain/zone_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Une zone et ce qu'elle contient : chemin (bloc > etage > appartement), sa propre fiche
/// (superficie, ouvriers) et ses sous-zones, que l'on ouvre l'une apres l'autre. « Ajouter des
/// sous-zones » cree d'un coup, par exemple, 4 appartements de 85 m² dans cet etage.
class ZoneNodeScreen extends StatelessWidget {
  const ZoneNodeScreen({
    required this.user,
    required this.remote,
    required this.zonesRepository,
    required this.siteId,
    required this.zoneId,
    required this.onOpenZone,
    required this.onEditZone,
    super.key,
  });

  final AuthUser user;
  final TeamRemote remote;
  final ZonesRepository zonesRepository;
  final String siteId;
  final String zoneId;
  final void Function(ZoneRow zone) onOpenZone;

  /// Ouvre « Modifier la zone » ; au retour, les ouvriers et surfaces sont relus.
  final Future<void> Function(ZoneRow zone) onEditZone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = context.watch<SiteDetailCubit>().state;
    final team = context.watch<ZoneTeamCubit>().state;
    final tree = ZoneTree(detail.zones);
    final zone = tree.byId(zoneId);
    final active = detail.site != null && detail.site!.archivedAt == null;
    final actions = ZoneActions(
      user: user,
      remote: remote,
      zones: zonesRepository,
      siteId: siteId,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          zone == null
              ? l10n.siteZonesTitle
              : Formatters.isolateLtr(zoneShortLabel(l10n, zone)),
        ),
        actions: [
          IconButton(
            tooltip: l10n.actionRefresh,
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ZoneTeamCubit>().load(),
          ),
        ],
      ),
      body: !detail.loaded
          ? const Center(child: CircularProgressIndicator())
          : zone == null
          ? Center(child: Text(l10n.siteNoZones))
          : RefreshIndicator(
              onRefresh: () => context.read<ZoneTeamCubit>().load(),
              child: _body(context, tree, zone, team, actions, active),
            ),
    );
  }

  double? _area(ZoneRow zone, ZoneTeamState team) =>
      zone.area?.toDouble() ?? team.areas[zone.id];

  Widget _body(
    BuildContext context,
    ZoneTree tree,
    ZoneRow zone,
    ZoneTeamState team,
    ZoneActions actions,
    bool active,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final children = tree.childrenOf(zone.id);
    final canAddChildren =
        actions.canCreateZones(siteActive: active) && zone.archivedAt == null;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      children: [
        if (team.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              team.error is NetworkApiException ||
                      team.error is TimeoutApiException
                  ? l10n.teamOnlineOnly
                  : apiErrorMessage(l10n, team.error!),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        _Breadcrumb(
          path: tree.pathTo(zone.id),
          onOpen: onOpenZone,
          current: zone.id,
        ),
        ZoneCard(
          zone: zone,
          area: _area(zone, team),
          workers: team.workersByZone[zone.id] ?? const [],
          childCount: children.length,
          onEdit: actions.canEdit(zone, siteActive: active)
              ? () async {
                  await onEditZone(zone);
                  if (context.mounted) {
                    await context.read<ZoneTeamCubit>().load();
                  }
                }
              : null,
          onDuplicate: actions.canDuplicate(zone, siteActive: active)
              ? () => actions.duplicate(
                  context,
                  zone,
                  containedCount: tree.descendantCount(zone.id),
                )
              : null,
          onDelete:
              actions.canDelete(
                zone,
                siteActive: active,
                hasWorkers:
                    (team.workersByZone[zone.id] ?? const []).isNotEmpty,
              )
              ? () async {
                  final deleted = await actions.delete(
                    context,
                    zone,
                    containedCount: tree.descendantCount(zone.id),
                  );
                  if (deleted && context.mounted) {
                    await Navigator.of(context).maybePop();
                  }
                }
              : null,
          // Un ouvrier peut etre confie a n'importe quel niveau : bloc, etage, appartement, chambre.
          onAssign: actions.canAssign(zone, siteActive: active)
              ? () => actions.assign(context, zone, _area(zone, team))
              : null,
          onProgress: user.can(Permissions.tasksUpdate)
              ? (worker) => actions.progress(context, worker)
              : null,
          onComplete: user.can(Permissions.tasksUpdate)
              ? (worker) => actions.complete(context, worker)
              : null,
        ),
        if (canAddChildren) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => actions.addStructure(
              context,
              parent: zone,
              parentTitle: Formatters.isolateLtr(
                tree
                    .pathTo(zone.id)
                    .map((z) => zoneShortLabel(l10n, z))
                    .join(' › '),
              ),
            ),
            icon: const Icon(Icons.add_home_work),
            label: Text(l10n.structureAddChildren),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Text(l10n.zoneContents, style: theme.textTheme.titleMedium),
        if (children.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.zoneNoChildren, style: theme.textTheme.bodyLarge),
          ),
        for (final child in children)
          _ChildTile(
            key: ValueKey(child.id),
            zone: child,
            area: _area(child, team),
            childCount: tree.childCount(child.id),
            onTap: () => onOpenZone(child),
          ),
      ],
    );
  }
}

/// Bloc > Etage 03 > Appartement 02 : chaque element ramene a sa zone.
class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({
    required this.path,
    required this.onOpen,
    required this.current,
  });

  final List<ZoneRow> path;
  final void Function(ZoneRow zone) onOpen;
  final String current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < path.length; i++) ...[
          if (i > 0) const Icon(Icons.chevron_right, size: 18),
          ActionChip(
            label: Text(Formatters.isolateLtr(zoneShortLabel(l10n, path[i]))),
            onPressed: path[i].id == current ? null : () => onOpen(path[i]),
          ),
        ],
      ],
    );
  }
}

class _ChildTile extends StatelessWidget {
  const _ChildTile({
    required this.zone,
    required this.area,
    required this.childCount,
    required this.onTap,
    super.key,
  });

  final ZoneRow zone;
  final double? area;
  final int childCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final elevation = zone.elevation;
    final details = [
      if (area != null) quantityText(l10n, area!, MeasureUnit.m2),
      if (childCount > 0) l10n.zoneChildCount(childCount),
      if (zone.archivedAt != null) l10n.zoneArchivedBadge,
      if (zone.isPending) l10n.zonePendingBadge,
    ];
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: zone.archivedAt != null
            ? AppColors.surfaceContainer
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.steel),
      ),
      child: ListTile(
        minTileHeight: AppSizes.primaryButtonHeight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
        onTap: onTap,
        leading: elevation == null
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: LtrText(
                  elevationWithUnit(elevation),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
        title: Text(
          Formatters.isolateLtr(zoneShortLabel(l10n, zone)),
          style: theme.textTheme.titleMedium,
        ),
        subtitle: details.isEmpty ? null : Text(details.join(' · ')),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
