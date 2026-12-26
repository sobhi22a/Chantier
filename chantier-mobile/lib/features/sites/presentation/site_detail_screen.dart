import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/theme/terrain_styles.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:chantier_mobile/features/materials/domain/delivery_form_rules.dart';
import 'package:chantier_mobile/features/sites/domain/site_format.dart';
import 'package:chantier_mobile/features/sites/presentation/site_detail_cubit.dart';
import 'package:chantier_mobile/features/zones/domain/zone_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Fiche d'un chantier (US-SOCLE-007) : informations, zones groupees par bloc, personnes
/// affectees. Entierement lue dans la base locale : complete hors ligne (CA-007.5).
class SiteDetailScreen extends StatelessWidget {
  const SiteDetailScreen({
    required this.onAddZone,
    this.onOpenRequests,
    this.onNewRequest,
    this.onOpenApprovals,
    this.onOpenToReceive,
    this.onOpenToReception,
    this.onOpenDeliveries,
    this.onOpenZones,
    this.onOpenWorkers,
    this.onOpenTasks,
    this.onOpenAttendance,
    this.onEditSite,
    this.onManageMembers,
    this.onArchiveSite,
    this.onRestoreSite,
    super.key,
  });

  /// Ouvre l'ajout de zone (visible seulement avec la permission `Zones.Create`).
  final void Function(SiteRow site) onAddZone;

  /// Actions rapides des demandes de materiaux (US-MAT) : chacune n'apparait **que** si
  /// l'utilisateur en a la permission (jamais grisee).
  final void Function(SiteRow site)? onOpenRequests;
  final void Function(SiteRow site)? onNewRequest;
  final void Function(SiteRow site)? onOpenApprovals;

  /// Livraisons : « A recevoir », « A receptionner », « Livraisons » (chacune seulement avec sa
  /// permission, jamais grisee).
  final void Function(SiteRow site)? onOpenToReceive;
  final void Function(SiteRow site)? onOpenToReception;
  final void Function(SiteRow site)? onOpenDeliveries;

  /// Zones (avec leurs ouvriers) et ouvriers du chantier : ecrans propres, en ligne.
  final void Function(SiteRow site)? onOpenZones;
  final void Function(SiteRow site)? onOpenWorkers;

  /// « Tâches et travail » : seulement avec `Tasks.View`.
  final void Function(SiteRow site)? onOpenTasks;

  /// Pointage (ADR 0027), saisi hors ligne : seulement avec `Attendance.Update`.
  final void Function(SiteRow site)? onOpenAttendance;

  /// Gestion du chantier (en ligne, comme le web) : chacune seulement avec son droit
  /// (`Sites.Update`, `SiteMembers.Update`, `Sites.Delete`), jamais grisee.
  final void Function(SiteRow site)? onEditSite;
  final void Function(SiteRow site)? onManageMembers;
  final void Function(SiteRow site)? onArchiveSite;
  final void Function(SiteRow site)? onRestoreSite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<SiteDetailCubit>().state;
    final site = state.site;
    final user = context.watch<AuthBloc>().state.user;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          site == null ? l10n.sitesTitle : siteDisplayName(site, languageCode),
        ),
      ),
      body: !state.loaded
          ? const Center(child: CircularProgressIndicator())
          : site == null
          // Chantier absent du telephone : « introuvable », jamais un detail technique (CA-007.7).
          ? Center(
              child: Text(
                l10n.siteNotFound,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          : _lazyBody(
              context,
              state: state,
              site: site,
              languageCode: languageCode,
              canAdd:
                  site.archivedAt == null &&
                  (user?.can(Permissions.zonesCreate) ?? false),
              user: user,
            ),
    );
  }

  bool _canCreateRequest(SiteRow site, AuthUser? user) =>
      onNewRequest != null &&
      site.archivedAt == null &&
      (user?.can(Permissions.requestsCreate) ?? false);

  bool _canViewRequests(AuthUser? user) =>
      onOpenRequests != null && (user?.can(Permissions.requestsView) ?? false);

  bool _canApprove(AuthUser? user) =>
      onOpenApprovals != null &&
      (user?.can(Permissions.requestsApprove) ?? false);

  bool _canToReceive(AuthUser? user) =>
      onOpenToReceive != null && (user?.canRecordDelivery ?? false);

  bool _canToReception(AuthUser? user) =>
      onOpenToReception != null && (user?.canReceiveRequests ?? false);

  bool _canDeliveries(AuthUser? user) =>
      onOpenDeliveries != null &&
      (user?.can(Permissions.deliveriesView) ?? false);

  List<_ActionCardData> _actions(
    AppLocalizations l10n,
    SiteRow site,
    AuthUser? user,
    bool canAddZone,
  ) => [
    if (onOpenAttendance != null &&
        site.archivedAt == null &&
        (user?.can(Permissions.attendanceUpdate) ?? false))
      _ActionCardData(
        icon: Icons.how_to_reg,
        label: l10n.attendanceTitle,
        primary: true,
        onTap: () => onOpenAttendance!(site),
      ),
    if (_canCreateRequest(site, user))
      _ActionCardData(
        icon: Icons.add_circle,
        label: l10n.requestNew,
        primary: true,
        onTap: () => onNewRequest!(site),
      ),
    if (canAddZone)
      _ActionCardData(
        icon: Icons.add_location_alt,
        label: l10n.siteNewZone,
        primary: true,
        onTap: () => onAddZone(site),
      ),
    if (onOpenZones != null)
      _ActionCardData(
        icon: Icons.grid_view,
        label: l10n.siteZonesTitle,
        onTap: () => onOpenZones!(site),
      ),
    if (onOpenWorkers != null &&
        (user?.can(Permissions.siteTiersView) ?? false))
      _ActionCardData(
        icon: Icons.engineering,
        label: l10n.workersTitle,
        onTap: () => onOpenWorkers!(site),
      ),
    if (onOpenTasks != null && (user?.can(Permissions.tasksView) ?? false))
      _ActionCardData(
        icon: Icons.task_alt,
        label: l10n.tasksTitle,
        onTap: () => onOpenTasks!(site),
      ),
    if (_canViewRequests(user))
      _ActionCardData(
        icon: Icons.list_alt,
        label: l10n.requestsOpen,
        onTap: () => onOpenRequests!(site),
      ),
    if (_canApprove(user))
      _ActionCardData(
        icon: Icons.fact_check,
        label: l10n.approvalsTitle,
        onTap: () => onOpenApprovals!(site),
      ),
    if (_canToReceive(user))
      _ActionCardData(
        icon: Icons.local_shipping,
        label: l10n.toReceiveTitle,
        onTap: () => onOpenToReceive!(site),
      ),
    if (_canToReception(user))
      _ActionCardData(
        icon: Icons.inventory,
        label: l10n.toReceptionTitle,
        onTap: () => onOpenToReception!(site),
      ),
    if (_canDeliveries(user))
      _ActionCardData(
        icon: Icons.receipt_long,
        label: l10n.deliveriesTitle,
        onTap: () => onOpenDeliveries!(site),
      ),
    if (onEditSite != null &&
        site.archivedAt == null &&
        (user?.can(Permissions.sitesUpdate) ?? false))
      _ActionCardData(
        icon: Icons.edit_outlined,
        label: l10n.siteActionEdit,
        onTap: () => onEditSite!(site),
      ),
    if (onManageMembers != null &&
        (user?.can(Permissions.siteMembersUpdate) ?? false))
      _ActionCardData(
        icon: Icons.group_add_outlined,
        label: l10n.siteActionMembers,
        onTap: () => onManageMembers!(site),
      ),
    if (onArchiveSite != null &&
        site.archivedAt == null &&
        (user?.can(Permissions.sitesDelete) ?? false))
      _ActionCardData(
        icon: Icons.inventory_2_outlined,
        label: l10n.siteActionArchive,
        onTap: () => onArchiveSite!(site),
      ),
    if (onRestoreSite != null &&
        site.archivedAt != null &&
        (user?.can(Permissions.sitesDelete) ?? false))
      _ActionCardData(
        icon: Icons.unarchive_outlined,
        label: l10n.siteActionRestore,
        onTap: () => onRestoreSite!(site),
      ),
  ];

  /// Fiche **paresseuse** (R1-15) : blocs, zones et personnes sont aplatis en une seule liste
  /// d'elements construits a la demande par `ListView.builder`. Une centaine de zones (ecoles,
  /// logements) ne reconstruit que ce qui est visible, meme quand une premiere synchro reecrit la
  /// table par pages de 200.
  Widget _lazyBody(
    BuildContext context, {
    required SiteDetailState state,
    required SiteRow site,
    required String languageCode,
    required bool canAdd,
    required AuthUser? user,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const gap = SizedBox(height: 24);
    final items = <Widget Function(BuildContext)>[
      (_) => _InfoCard(
        site: site,
        languageCode: languageCode,
        showAmount: user?.canViewContractAmount ?? false,
      ),
      (_) => gap,
      (_) => _ActionCards(actions: _actions(l10n, site, user, canAdd)),
      (_) => gap,
    ];

    // Avec l'ecran « Zones » (production), la fiche ne montre plus la liste des zones : elle
    // reste ici seulement quand l'ecran n'est pas branche (tests de la fiche).
    if (onOpenZones == null) {
      items
        ..add((_) => const _ZonesHeader())
        ..add((_) => const SizedBox(height: 8));
      if (state.zones.isEmpty) {
        items.add(
          (_) => Text(l10n.siteNoZones, style: theme.textTheme.bodyLarge),
        );
      } else {
        String? currentBlock;
        for (final zone in state.zones) {
          if (zone.block != currentBlock) {
            currentBlock = zone.block;
            final block = zone.block;
            items.add(
              (context) => Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: LtrText(block, style: context.keyValueStyle),
              ),
            );
          }
          items.add((_) => ZoneTile(key: ValueKey(zone.id), zone: zone));
        }
      }
    }

    if (state.members.isNotEmpty) {
      items
        ..add((_) => gap)
        ..add(
          (_) => Text(l10n.siteMembersTitle, style: theme.textTheme.titleLarge),
        )
        ..add((_) => const SizedBox(height: 8));
      for (final member in state.members) {
        items.add((_) => _MemberTile(key: ValueKey(member.id), member: member));
      }
    }
    items
      ..add((_) => gap)
      ..add((_) => _AuditLines(site: site));

    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      itemCount: items.length,
      itemBuilder: (context, index) => items[index](context),
    );
  }
}

/// Cartes d'action du chantier (hub) : chacune n'apparait **que** si l'utilisateur en a la
/// permission (jamais grisee). Deux cartes par ligne, 112 dp de haut : gants et plein soleil.
class _ActionCards extends StatelessWidget {
  const _ActionCards({required this.actions});

  final List<_ActionCardData> actions;

  @override
  Widget build(BuildContext context) {
    const spacing = 12.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - spacing) / 2;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final action in actions)
              SizedBox(
                width: width,
                child: _ActionCard(data: action),
              ),
          ],
        );
      },
    );
  }
}

class _ActionCardData {
  const _ActionCardData({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Carte mise en avant (creation) : fond plein.
  final bool primary;
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.data});

  final _ActionCardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = data.primary ? Colors.white : AppColors.primary;
    return Card(
      color: data.primary ? AppColors.primary : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: data.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 112),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(data.icon, size: 36, color: foreground),
                const SizedBox(height: 8),
                Text(
                  data.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: data.primary ? Colors.white : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.site,
    required this.languageCode,
    required this.showAmount,
  });

  final SiteRow site;
  final String languageCode;

  /// Montant global du marche : reserve a la Direction (directeur general).
  final bool showAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = showAmount ? site.contractAmount : null;
    final coordinates = coordinatesText(site);
    final end = site.contractualEndDate;
    final ods = site.odsDate;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LtrText(site.code, style: context.keyValueStyle),
            if (site.archivedAt != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.inventory_2,
                    size: 18,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.sitesArchivedBadge,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: AppColors.warning),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            _Line(l10n.siteType, Text(siteTypeLabel(l10n, site.type))),
            _Line(l10n.siteWilaya, Text(site.wilaya)),
            _Line(l10n.siteCommune, Text(site.commune)),
            if (coordinates != null)
              _Line(l10n.siteCoordinates, LtrText(coordinates)),
            _Line(l10n.siteOwner, Text(site.owner)),
            if (site.contractNumber != null)
              _Line(l10n.siteContractNumber, LtrText(site.contractNumber!)),
            // Pas de ligne du tout sans la permission : le champ n'existe pas (CA-007.4).
            if (amount != null)
              _Line(
                l10n.siteContractAmount,
                LtrText(contractAmountText(amount)),
              ),
            if (site.delayDays != null)
              _Line(l10n.siteDelay, Text(l10n.siteDelayDays(site.delayDays!))),
            if (ods != null) _Line(l10n.siteOds, LtrText(Formatters.date(ods))),
            // « A definir » : pas de date inventee (CA-007.3).
            _Line(
              l10n.siteEndDate,
              end == null
                  ? Text(l10n.siteToDefine)
                  : LtrText(Formatters.date(end)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: DefaultTextStyle.merge(
              style: theme.textTheme.bodyLarge,
              child: value,
            ),
          ),
        ],
      ),
    );
  }
}

/// Titre « Zones » (la creation se fait par la carte « Nouvelle zone »).
class _ZonesHeader extends StatelessWidget {
  const _ZonesHeader();

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context).siteZonesTitle,
    style: Theme.of(context).textTheme.titleLarge,
  );
}

/// Une zone : cote signee et local ; marque « En attente d'envoi » si creee hors ligne.
class ZoneTile extends StatelessWidget {
  const ZoneTile({required this.zone, super.key});

  final ZoneRow zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final elevation = zone.elevation;
    final room = roomLabelText(l10n, zone);
    final title = [
      if (elevation != null)
        Formatters.isolateLtr(elevationWithUnit(elevation)),
      ?room,
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title.isEmpty ? '—' : title),
      trailing: zone.isPending
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.schedule, size: 18, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  l10n.zonePendingBadge,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: AppColors.primary),
                ),
              ],
            )
          : null,
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, super.key});

  final SiteMemberRow member;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.person),
      // Nom et role seulement : jamais de telephone (CA-017.4).
      title: Text(Formatters.isolateName(member.fullName)),
      subtitle: Text(roleLabel(l10n, member.role)),
    );
  }
}

class _AuditLines extends StatelessWidget {
  const _AuditLines({required this.site});

  final SiteRow site;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant);
    String when(DateTime value) =>
        Formatters.isolateLtr(Formatters.dateTime(value));
    final updatedAt = site.updatedAt;
    final updatedBy = site.updatedByName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.siteCreatedBy(
            Formatters.isolateName(site.createdByName),
            when(site.createdAt),
          ),
          style: style,
        ),
        if (updatedAt != null && updatedBy != null)
          Text(
            l10n.siteUpdatedBy(
              Formatters.isolateName(updatedBy),
              when(updatedAt),
            ),
            style: style,
          ),
      ],
    );
  }
}
