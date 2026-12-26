import 'dart:async';

import 'package:chantier_mobile/core/di/injection.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/core/router/go_router_refresh_stream.dart';
import 'package:chantier_mobile/core/sync/current_site.dart';
import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/core/sync/sync_engine.dart';
import 'package:chantier_mobile/core/sync/sync_scheduler.dart';
import 'package:chantier_mobile/core/widgets/authenticated_shell.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/converters/date_only_text.dart';
import 'package:chantier_mobile/database/daos/material_requests_dao.dart';
import 'package:chantier_mobile/database/tables/outbox_operations.dart';
import 'package:chantier_mobile/features/attendance/data/attendance_repository.dart';
import 'package:chantier_mobile/features/attendance/domain/attendance_models.dart';
import 'package:chantier_mobile/features/attendance/presentation/attendance_screen.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/auth/domain/auth_repository.dart';
import 'package:chantier_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:chantier_mobile/features/auth/presentation/screens/change_password_screen.dart';
import 'package:chantier_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:chantier_mobile/features/auth/presentation/screens/logout_screen.dart';
import 'package:chantier_mobile/features/auth/presentation/screens/splash_screen.dart';
import 'package:chantier_mobile/features/cash/data/cash_categories_remote.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/catalog/data/catalog_remote.dart';
import 'package:chantier_mobile/features/catalog/domain/catalog_product.dart';
import 'package:chantier_mobile/features/catalog/presentation/product_form_screen.dart';
import 'package:chantier_mobile/features/catalog/presentation/products_screen.dart';
import 'package:chantier_mobile/features/catalog/presentation/supplier_form_screen.dart';
import 'package:chantier_mobile/features/catalog/presentation/suppliers_screen.dart';
import 'package:chantier_mobile/core/api/generated/export.dart'
    show SupplierResponse;
import 'package:chantier_mobile/features/cash/data/cash_photo_viewer.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_box_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_box_detail_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_boxes_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_boxes_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_detail_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_form_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_follow_box_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_follow_expense_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_advances_screen.dart';
import 'package:chantier_mobile/features/materials/data/orders_remote.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/order_edit_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/order_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/purchase_order_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/orders/to_order_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_follow_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_return_form_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_review_screen.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_transfer_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_transfer_detail_screen.dart';
import 'package:chantier_mobile/features/materials/data/deliveries_repository.dart';
import 'package:chantier_mobile/features/materials/data/history_remote.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart';
import 'package:chantier_mobile/features/materials/data/photo_capture.dart';
import 'package:chantier_mobile/features/materials/data/photo_files.dart';
import 'package:chantier_mobile/features/materials/data/photo_remote.dart';
import 'package:chantier_mobile/features/materials/data/supplier_contact.dart';
import 'package:chantier_mobile/features/materials/domain/delivery_form_rules.dart';
import 'package:chantier_mobile/features/materials/domain/delivery_listing.dart';
import 'package:chantier_mobile/features/materials/domain/delivery_operations.dart';
import 'package:chantier_mobile/features/materials/domain/delivery_overlay.dart';
import 'package:chantier_mobile/features/materials/domain/request_operations.dart';
import 'package:chantier_mobile/features/materials/domain/request_overlay.dart';
import 'package:chantier_mobile/features/materials/presentation/approvals/approvals_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/all_delivered_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/deliveries_cubit.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/deliveries_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/delivery_detail_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/delivery_form_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/to_receive_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/deliveries/to_reception_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/requests/request_detail_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/requests/request_form_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/requests/requests_cubit.dart';
import 'package:chantier_mobile/features/materials/presentation/requests/requests_screen.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_labels.dart';
import 'package:chantier_mobile/features/settings/data/units_remote.dart';
import 'package:chantier_mobile/features/settings/presentation/settings_screen.dart';
import 'package:chantier_mobile/features/settings/presentation/units_screen.dart';
import 'package:chantier_mobile/features/sites/data/sites_repository.dart';
import 'package:chantier_mobile/features/sites/data/sites_admin_remote.dart';
import 'package:chantier_mobile/features/sites/presentation/admin/site_admin_actions.dart';
import 'package:chantier_mobile/features/sites/presentation/admin/site_form_screen.dart';
import 'package:chantier_mobile/features/sites/presentation/admin/site_members_screen.dart';
import 'package:chantier_mobile/features/sites/presentation/admin/site_types_screen.dart';
import 'package:chantier_mobile/features/sites/presentation/site_detail_cubit.dart';
import 'package:chantier_mobile/features/sites/presentation/site_detail_screen.dart';
import 'package:chantier_mobile/features/sites/presentation/sites_cubit.dart';
import 'package:chantier_mobile/features/sites/presentation/sites_screen.dart';
import 'package:chantier_mobile/features/sync_queue/presentation/conflict_review_screen.dart';
import 'package:chantier_mobile/features/sync_queue/presentation/delivery_review_screen.dart';
import 'package:chantier_mobile/features/sync_queue/presentation/pending_operations_screen.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/tasks_cubit.dart';
import 'package:chantier_mobile/features/team/presentation/tasks_screen.dart';
import 'package:chantier_mobile/features/team/presentation/workers_cubit.dart';
import 'package:chantier_mobile/features/team/presentation/workers_screen.dart';
import 'package:chantier_mobile/features/team/presentation/zone_team_cubit.dart';
import 'package:chantier_mobile/features/team/presentation/zone_node_screen.dart';
import 'package:chantier_mobile/features/team/presentation/zones_screen.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:chantier_mobile/features/zones/presentation/add_zone_screen.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart'
    show
        AlertDialog,
        CircularProgressIndicator,
        FilledButton,
        ScaffoldMessenger,
        SnackBar,
        Text,
        TextButton,
        showDialog;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Routes de l'application. La redirection suit l'etat d'authentification
/// (`refreshListenable` + `redirect`, comme Kardinal) : pas de session -> connexion ; mot de passe
/// provisoire -> changement obligatoire ; sinon l'application.
abstract final class AppRouter {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String changePassword = '/change-password';
  static const String sites = '/';
  static const String pending = '/pending';
  static const String cash = '/cash';

  /// Suivi des caisses par la direction (en ligne).
  static const String cashFollow = '/cash-follow';
  static const String cashAdvances = '/cash-advances';
  static const String toOrder = '/to-order';
  static const String orderRequests = '/to-order/order';
  static String purchaseOrder(String siteId, String purchaseOrderId) =>
      '/purchase-orders/$siteId/$purchaseOrderId';

  static String cashFollowBox(String cashBoxId) => '/cash-follow/$cashBoxId';

  static String cashFollowExpense(String cashBoxId, String expenseId) =>
      '/cash-follow/$cashBoxId/$expenseId';
  static const String settings = '/settings';
  static const String units = '/settings/units';
  static const String products = '/catalog/products';
  static const String productForm = '/catalog/products/form';
  static const String suppliers = '/catalog/suppliers';
  static const String supplierForm = '/catalog/suppliers/form';
  static const String logout = '/logout';

  static String siteDetail(String siteId) => '/sites/$siteId';

  static String newZone(String siteId) => '/sites/$siteId/zones/new';

  static String zones(String siteId) => '/sites/$siteId/zones';
  static String zoneNode(String siteId, String zoneId) =>
      '/sites/$siteId/zone/$zoneId';

  static String editZone(String siteId, String zoneId) =>
      '/sites/$siteId/zone/$zoneId/edit';

  static String workers(String siteId) => '/sites/$siteId/workers';

  static String tasks(String siteId) => '/sites/$siteId/tasks';

  static String attendance(String siteId, [DateTime? date]) =>
      '/sites/$siteId/attendance'
      '${date == null ? '' : '?date=${DateOnlyTextConverter.format(date)}'}';

  static String requests(String siteId) => '/sites/$siteId/requests';

  static String newRequest(String siteId) => '/sites/$siteId/requests/new';

  static String approvals(String siteId) => '/sites/$siteId/requests/approvals';

  static String cashBoxDetail(String cashBoxId) => '/cash/$cashBoxId';

  static String newCashExpense(String cashBoxId) => '/cash/$cashBoxId/new';

  static String cashExpenseDetail(String cashBoxId, String expenseId) =>
      '/cash/$cashBoxId/$expenseId';

  static String editCashExpense(String cashBoxId, String expenseId) =>
      '/cash/$cashBoxId/$expenseId/edit';

  static String newCashReturn(String cashBoxId) =>
      '/cash/$cashBoxId/new-return';

  static String cashTransferDetail(String cashBoxId, String transferId) =>
      '/cash/$cashBoxId/transfer/$transferId';

  static String requestDetail(String siteId, String requestId) =>
      '/sites/$siteId/requests/$requestId';

  static String editRequest(String siteId, String requestId) =>
      '/sites/$siteId/requests/$requestId/edit';

  static const String newSite = '/sites/new';
  static const String siteTypes = '/site-types';

  static String editSite(String siteId) => '/sites/$siteId/edit-site';

  static String siteMembers(String siteId) => '/sites/$siteId/members';

  static String editOrder(String siteId, String requestId) =>
      '/sites/$siteId/requests/$requestId/edit-order';

  static String toReceive(String siteId) => '/sites/$siteId/receive';

  /// « Tout livre » d'un bon de commande (ses lignes passent en `extra`).
  static String allDelivered(String siteId) => '/sites/$siteId/receive/order';

  /// « Recevoir » une livraison pour une commande (la demande passe en `extra`).
  static String receive(String siteId, String requestId) =>
      '/sites/$siteId/receive/$requestId';

  static String toReception(String siteId) => '/sites/$siteId/reception';

  static String deliveries(String siteId) => '/sites/$siteId/deliveries';

  /// Livraison sans demande (fait de chantier, enregistree « Non rattachee »).
  static String newDelivery(String siteId) => '/sites/$siteId/deliveries/new';

  static String deliveryDetail(String siteId, String deliveryId) =>
      '/sites/$siteId/deliveries/$deliveryId';

  static String editDelivery(String siteId, String deliveryId) =>
      '/sites/$siteId/deliveries/$deliveryId/edit';

  /// « A verifier » : une saisie de demande refusee ou en conflit.
  static String review(int operationId) => '/review/$operationId';

  /// Redirection selon l'etat d'authentification (fonction pure, testee seule).
  static String? redirectFor(AuthStatus status, String location) {
    switch (status) {
      case AuthStatus.unknown:
        return location == splash ? null : splash;
      case AuthStatus.unauthenticated:
        return location == login ? null : login;
      case AuthStatus.passwordChangeRequired:
        return location == changePassword ? null : changePassword;
      case AuthStatus.authenticated:
        const authScreens = {splash, login, changePassword};
        return authScreens.contains(location) ? sites : null;
    }
  }

  static GoRouter create(AuthBloc authBloc) => GoRouter(
    initialLocation: splash,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) =>
        redirectFor(authBloc.state.status, state.matchedLocation),
    routes: [
      GoRoute(path: splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: changePassword,
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AuthenticatedShell(
          userId: authBloc.state.user!.id,
          database: sl<AppDatabase>(),
          engine: sl<SyncEngine>(),
          scheduler: sl<SyncScheduler>(),
          onOpenPending: () => context.push(pending),
          child: child,
        ),
        routes: [
          GoRoute(
            path: sites,
            builder: (context, state) => BlocProvider(
              create: (_) => SitesCubit(sl<SitesRepository>()),
              child: SitesScreen(
                onOpenSite: (site) async {
                  // Ouvrir un chantier le rend courant (CA-010.1).
                  final current = context.read<CurrentSiteCubit>();
                  await current.select(site.id);
                  if (context.mounted) await context.push(siteDetail(site.id));
                },
                onOpenCash: authBloc.state.user!.can(Permissions.cashBoxesUse)
                    ? () => context.push(cash)
                    : null,
                onOpenCashFollow:
                    authBloc.state.user!.can(Permissions.cashBoxesViewAll) ||
                        authBloc.state.user!.can(
                          Permissions.cashExpensesControl,
                        )
                    ? () => context.push(cashFollow)
                    : null,
                onOpenToOrder:
                    authBloc.state.user!.can(Permissions.ordersCreate)
                    ? () => context.push(toOrder)
                    : null,
                onNewSite: authBloc.state.user!.can(Permissions.sitesCreate)
                    ? () async {
                        final saved = await context.push<bool>(newSite);
                        if (saved ?? false) unawaited(sl<SyncEngine>().run());
                      }
                    : null,
                onOpenSiteTypes:
                    authBloc.state.user!.can(Permissions.siteTypesCreate) ||
                        authBloc.state.user!.can(Permissions.siteTypesUpdate) ||
                        authBloc.state.user!.can(Permissions.siteTypesDelete)
                    ? () => context.push(siteTypes)
                    : null,
                onOpenSettings: () => context.push(settings),
              ),
            ),
            routes: [
              GoRoute(
                path: 'sites/new',
                builder: (context, state) => SiteFormScreen(
                  remote: sl<SitesAdminRemote>(),
                  canEditAmount: authBloc.state.user!.canViewContractAmount,
                ),
              ),
              GoRoute(
                path: 'site-types',
                builder: (context, state) {
                  final user = authBloc.state.user!;
                  return SiteTypesScreen(
                    remote: sl<SitesAdminRemote>(),
                    canCreate: user.can(Permissions.siteTypesCreate),
                    canUpdate: user.can(Permissions.siteTypesUpdate),
                    canDelete: user.can(Permissions.siteTypesDelete),
                  );
                },
              ),
              GoRoute(
                path: 'sites/:siteId',
                builder: (context, state) => BlocProvider(
                  create: (_) => SiteDetailCubit(
                    repository: sl<SitesRepository>(),
                    siteId: state.pathParameters['siteId']!,
                  ),
                  child: SiteDetailScreen(
                    onAddZone: (site) => context.push(newZone(site.id)),
                    onOpenRequests: (site) => context.push(requests(site.id)),
                    onNewRequest: (site) => context.push(newRequest(site.id)),
                    onOpenApprovals: (site) => context.push(approvals(site.id)),
                    onOpenToReceive: (site) => context.push(toReceive(site.id)),
                    onOpenToReception: (site) =>
                        context.push(toReception(site.id)),
                    onOpenDeliveries: (site) =>
                        context.push(deliveries(site.id)),
                    onOpenZones: (site) => context.push(zones(site.id)),
                    onOpenWorkers: (site) => context.push(workers(site.id)),
                    onOpenTasks: (site) => context.push(tasks(site.id)),
                    onOpenAttendance: (site) =>
                        context.push(attendance(site.id)),
                    onEditSite: (site) async {
                      final saved = await context.push<bool>(editSite(site.id));
                      if (saved ?? false) unawaited(sl<SyncEngine>().run());
                    },
                    onManageMembers: (site) async {
                      await context.push(siteMembers(site.id));
                      unawaited(sl<SyncEngine>().run());
                    },
                    onArchiveSite: (site) => archiveOrRestoreSite(
                      context,
                      remote: sl<SitesAdminRemote>(),
                      site: site,
                      restore: false,
                      onChanged: () => unawaited(sl<SyncEngine>().run()),
                    ),
                    onRestoreSite: (site) => archiveOrRestoreSite(
                      context,
                      remote: sl<SitesAdminRemote>(),
                      site: site,
                      restore: true,
                      onChanged: () => unawaited(sl<SyncEngine>().run()),
                    ),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'edit-site',
                    builder: (context, state) => SiteFormScreen(
                      remote: sl<SitesAdminRemote>(),
                      siteId: state.pathParameters['siteId'],
                      canEditAmount: authBloc.state.user!.canViewContractAmount,
                    ),
                  ),
                  GoRoute(
                    path: 'members',
                    builder: (context, state) => SiteMembersScreen(
                      remote: sl<SitesAdminRemote>(),
                      siteId: state.pathParameters['siteId']!,
                      canPick: authBloc.state.user!.can(Permissions.usersView),
                    ),
                  ),
                  GoRoute(
                    path: 'zones',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return MultiBlocProvider(
                        providers: [
                          BlocProvider(
                            create: (_) => SiteDetailCubit(
                              repository: sl<SitesRepository>(),
                              siteId: siteId,
                            ),
                          ),
                          BlocProvider(
                            create: (_) => ZoneTeamCubit(
                              remote: sl<TeamRemote>(),
                              siteId: siteId,
                              withWorkers: user.can(Permissions.tasksView),
                            ),
                          ),
                        ],
                        child: ZonesScreen(
                          user: user,
                          remote: sl<TeamRemote>(),
                          zonesRepository: sl<ZonesRepository>(),
                          siteId: siteId,
                          onAddZone: (site) => context.push(newZone(site.id)),
                          onOpenZone: (zone) =>
                              context.push(zoneNode(siteId, zone.id)),
                          onEditZone: (zone) async {
                            await context.push<bool>(
                              editZone(siteId, zone.id),
                              extra: zone,
                            );
                          },
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'zone/:zoneId',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return MultiBlocProvider(
                        providers: [
                          BlocProvider(
                            create: (_) => SiteDetailCubit(
                              repository: sl<SitesRepository>(),
                              siteId: siteId,
                            ),
                          ),
                          BlocProvider(
                            create: (_) => ZoneTeamCubit(
                              remote: sl<TeamRemote>(),
                              siteId: siteId,
                              withWorkers: user.can(Permissions.tasksView),
                            ),
                          ),
                        ],
                        child: ZoneNodeScreen(
                          user: user,
                          remote: sl<TeamRemote>(),
                          zonesRepository: sl<ZonesRepository>(),
                          siteId: siteId,
                          zoneId: state.pathParameters['zoneId']!,
                          onOpenZone: (zone) =>
                              context.push(zoneNode(siteId, zone.id)),
                          onEditZone: (zone) async {
                            await context.push<bool>(
                              editZone(siteId, zone.id),
                              extra: zone,
                            );
                          },
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final siteId = state.pathParameters['siteId']!;
                          final zone = state.extra;
                          if (zone is! ZoneRow) {
                            return const SplashScreen();
                          }
                          return AddZoneScreen(
                            siteId: siteId,
                            userId: authBloc.state.user!.id,
                            repository: sl<ZonesRepository>(),
                            remote: sl<TeamRemote>(),
                            canCreateRoomType: authBloc.state.user!.can(
                              Permissions.roomTypesCreate,
                            ),
                            editing: zone,
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'tasks',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return MultiBlocProvider(
                        providers: [
                          BlocProvider(
                            create: (_) => SiteDetailCubit(
                              repository: sl<SitesRepository>(),
                              siteId: siteId,
                            ),
                          ),
                          BlocProvider(
                            create: (_) => TasksCubit(
                              remote: sl<TeamRemote>(),
                              siteId: siteId,
                              withWorkers: user.can(Permissions.siteTiersView),
                              units: sl<UnitsRemote>(),
                            ),
                          ),
                          BlocProvider(
                            create: (_) => WorkReportCubit(
                              remote: sl<TeamRemote>(),
                              siteId: siteId,
                            ),
                          ),
                        ],
                        child: TasksScreen(
                          user: user,
                          remote: sl<TeamRemote>(),
                          siteId: siteId,
                          dialer: sl<PhoneDialer>(),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'attendance',
                    builder: (context, state) {
                      final date = state.uri.queryParameters['date'];
                      return AttendanceScreen(
                        repository: sl<AttendanceRepository>(),
                        userId: authBloc.state.user!.id,
                        siteId: state.pathParameters['siteId']!,
                        initialDate: date == null
                            ? null
                            : DateOnlyTextConverter.parse(date),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'workers',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return BlocProvider(
                        create: (_) => WorkersCubit(
                          remote: sl<TeamRemote>(),
                          siteId: siteId,
                          canBrowseDirectory: user.can(Permissions.tiersView),
                        ),
                        child: WorkersScreen(
                          user: user,
                          remote: sl<TeamRemote>(),
                          siteId: siteId,
                          dialer: sl<PhoneDialer>(),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'zones/new',
                    builder: (context, state) => AddZoneScreen(
                      siteId: state.pathParameters['siteId']!,
                      userId: authBloc.state.user!.id,
                      repository: sl<ZonesRepository>(),
                      remote: sl<TeamRemote>(),
                      canCreateRoomType: authBloc.state.user!.can(
                        Permissions.roomTypesCreate,
                      ),
                      replacing: state.extra is OutboxRow
                          ? state.extra! as OutboxRow
                          : null,
                    ),
                  ),
                  GoRoute(
                    path: 'receive',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return BlocProvider(
                        create: (_) => RequestsCubit(
                          repository: sl<MaterialsRepository>(),
                          siteId: siteId,
                          userId: user.id,
                          view: RequestListView.expected,
                        ),
                        child: ToReceiveScreen(
                          user: user,
                          onOpen: (view) => context.push(
                            // Sans le droit de saisir une livraison : le detail de la demande.
                            user.canRecordDelivery
                                ? receive(siteId, view.id)
                                : requestDetail(siteId, view.id),
                            extra: view,
                          ),
                          onWithoutRequest: user.canRecordDelivery
                              ? () => context.push(newDelivery(siteId))
                              : null,
                          onAllDelivered: user.canRecordDelivery
                              ? (lines) => context.push(
                                  allDelivered(siteId),
                                  extra: lines,
                                )
                              : null,
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'order',
                        // Sans les lignes (lien direct) : retour a la liste.
                        redirect: (context, state) =>
                            state.extra is List<RequestView>
                            ? null
                            : toReceive(state.pathParameters['siteId']!),
                        builder: (context, state) => AllDeliveredScreen(
                          siteId: state.pathParameters['siteId']!,
                          user: authBloc.state.user!,
                          lines: state.extra! as List<RequestView>,
                          deliveries: sl<DeliveriesRepository>(),
                          materials: sl<MaterialsRepository>(),
                        ),
                      ),
                      GoRoute(
                        path: ':requestId',
                        // Sans la demande (lien direct) : retour a la liste.
                        redirect: (context, state) => state.extra is RequestView
                            ? null
                            : toReceive(state.pathParameters['siteId']!),
                        builder: (context, state) => _deliveryForm(
                          context,
                          authBloc.state.user!,
                          state.pathParameters['siteId']!,
                          request: state.extra! as RequestView,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'reception',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return BlocProvider(
                        create: (_) => RequestsCubit(
                          repository: sl<MaterialsRepository>(),
                          siteId: siteId,
                          userId: user.id,
                          view: RequestListView.toReception,
                        ),
                        child: ToReceptionScreen(
                          user: user,
                          repository: sl<MaterialsRepository>(),
                          zones: sl<SitesRepository>().watchZones(siteId),
                          onOpen: (view) =>
                              context.push(requestDetail(siteId, view.id)),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'deliveries',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return BlocProvider(
                        create: (_) => DeliveriesCubit(
                          repository: sl<DeliveriesRepository>(),
                          siteId: siteId,
                          userId: user.id,
                          filter: state.extra is DeliveryListFilter
                              ? state.extra! as DeliveryListFilter
                              : DeliveryListFilter.all,
                        ),
                        child: DeliveriesScreen(
                          user: user,
                          onOpen: (view) =>
                              context.push(deliveryDetail(siteId, view.id)),
                          onNewWithoutRequest: user.canRecordDelivery
                              ? () => context.push(newDelivery(siteId))
                              : null,
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) {
                          final args = state.extra is DeliveryFormArgs
                              ? state.extra! as DeliveryFormArgs
                              : null;
                          return _deliveryForm(
                            context,
                            authBloc.state.user!,
                            state.pathParameters['siteId']!,
                            initial: args?.initial,
                            replacing: args?.replacing,
                          );
                        },
                      ),
                      GoRoute(
                        path: ':deliveryId',
                        builder: (context, state) {
                          final siteId = state.pathParameters['siteId']!;
                          final deliveryId =
                              state.pathParameters['deliveryId']!;
                          final user = authBloc.state.user!;
                          return BlocProvider(
                            create: (_) => DeliveryDetailCubit(
                              repository: sl<DeliveriesRepository>(),
                              deliveryId: deliveryId,
                              userId: user.id,
                            ),
                            child: DeliveryDetailScreen(
                              user: user,
                              deliveries: sl<DeliveriesRepository>(),
                              materials: sl<MaterialsRepository>(),
                              capture: sl<PhotoCapture>(),
                              files: sl<PhotoFiles>(),
                              viewer: sl<PhotoViewer>(),
                              history: sl<HistorySource>(),
                              onEdit: (view) => context.push(
                                editDelivery(siteId, deliveryId),
                                extra: DeliveryFormArgs(existing: view),
                              ),
                              onOpenRequest: (id) =>
                                  context.push(requestDetail(siteId, id)),
                              onReview: (view) async {
                                final operation = await _firstDeliveryToCheck(
                                  user.id,
                                  view,
                                );
                                if (operation != null && context.mounted) {
                                  await context.push(review(operation.id));
                                }
                              },
                            ),
                          );
                        },
                        routes: [
                          GoRoute(
                            path: 'edit',
                            // Sans les parametres (lien direct) : retour au detail.
                            redirect: (context, state) =>
                                state.extra is DeliveryFormArgs
                                ? null
                                : deliveryDetail(
                                    state.pathParameters['siteId']!,
                                    state.pathParameters['deliveryId']!,
                                  ),
                            builder: (context, state) {
                              final args = state.extra! as DeliveryFormArgs;
                              return _deliveryForm(
                                context,
                                authBloc.state.user!,
                                state.pathParameters['siteId']!,
                                existing: args.existing,
                                initial: args.initial,
                                replacing: args.replacing,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'requests',
                    builder: (context, state) {
                      final siteId = state.pathParameters['siteId']!;
                      final user = authBloc.state.user!;
                      return BlocProvider(
                        create: (_) => RequestsCubit(
                          repository: sl<MaterialsRepository>(),
                          siteId: siteId,
                          userId: user.id,
                          // Un chef d'equipe voit d'abord « Mes demandes » (CA-MAT-002.2).
                          mineOnly: user.role == 'ChefEquipe',
                        ),
                        child: RequestsScreen(
                          user: user,
                          zones: sl<SitesRepository>().watchZones(siteId),
                          onOpen: (view) =>
                              context.push(requestDetail(siteId, view.id)),
                          onNew: user.can(Permissions.requestsCreate)
                              ? () => context.push(newRequest(siteId))
                              : null,
                          onOpenApprovals: user.can(Permissions.requestsApprove)
                              ? () => context.push(approvals(siteId))
                              : null,
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) {
                          final siteId = state.pathParameters['siteId']!;
                          final args = state.extra is RequestFormArgs
                              ? state.extra! as RequestFormArgs
                              : null;
                          return RequestFormScreen(
                            siteId: siteId,
                            user: authBloc.state.user!,
                            repository: sl<MaterialsRepository>(),
                            zonesRepository: sl<ZonesRepository>(),
                            initial: args?.initial,
                            replacing: args?.replacing,
                            copyOf: args?.copyOf,
                            onSeeDuplicate: (id) =>
                                context.push(requestDetail(siteId, id)),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'approvals',
                        builder: (context, state) {
                          final siteId = state.pathParameters['siteId']!;
                          final user = authBloc.state.user!;
                          return BlocProvider(
                            create: (_) => RequestsCubit(
                              repository: sl<MaterialsRepository>(),
                              siteId: siteId,
                              userId: user.id,
                              view: RequestListView.toApprove,
                            ),
                            child: ApprovalsScreen(
                              user: user,
                              repository: sl<MaterialsRepository>(),
                              zones: sl<SitesRepository>().watchZones(siteId),
                              onOpen: (view) =>
                                  context.push(requestDetail(siteId, view.id)),
                            ),
                          );
                        },
                      ),
                      GoRoute(
                        path: ':requestId',
                        builder: (context, state) {
                          final siteId = state.pathParameters['siteId']!;
                          final requestId = state.pathParameters['requestId']!;
                          final user = authBloc.state.user!;
                          return BlocProvider(
                            create: (_) => RequestDetailCubit(
                              repository: sl<MaterialsRepository>(),
                              requestId: requestId,
                              userId: user.id,
                            ),
                            child: RequestDetailScreen(
                              user: user,
                              repository: sl<MaterialsRepository>(),
                              zones: sl<SitesRepository>().watchZones(siteId),
                              onEdit: (view) => context.push(
                                editRequest(siteId, requestId),
                                extra: RequestFormArgs(existing: view),
                              ),
                              deliveries: sl<DeliveriesRepository>(),
                              orders: sl<OrdersRemote>(),
                              onEditOrder: (view) async {
                                final changed = await context.push<bool>(
                                  editOrder(siteId, view.id),
                                );
                                if (changed ?? false) {
                                  unawaited(sl<SyncEngine>().run());
                                }
                              },
                              onOrderChanged: () =>
                                  unawaited(sl<SyncEngine>().run()),
                              history: sl<HistorySource>(),
                              contact: sl<SupplierContactSource>(),
                              dialer: sl<PhoneDialer>(),
                              onReceive: (view) => context.push(
                                receive(siteId, view.id),
                                extra: view,
                              ),
                              onDuplicate: (view) => context.push(
                                newRequest(siteId),
                                extra: RequestFormArgs(copyOf: view),
                              ),
                              onOpenDelivery: (delivery) => context.push(
                                deliveryDetail(siteId, delivery.id),
                              ),
                              onReception: (view) =>
                                  _receiveNow(context, user.id, view),
                              onReview: (view) async {
                                final operation = await _firstToCheck(
                                  user.id,
                                  view,
                                );
                                if (operation != null && context.mounted) {
                                  await context.push(review(operation.id));
                                }
                              },
                            ),
                          );
                        },
                        routes: [
                          GoRoute(
                            path: 'edit-order',
                            builder: (context, state) => OrderEditScreen(
                              remote: sl<OrdersRemote>(),
                              siteId: state.pathParameters['siteId']!,
                              requestId: state.pathParameters['requestId']!,
                              withPrices: authBloc.state.user!.can(
                                Permissions.pricesView,
                              ),
                            ),
                          ),
                          GoRoute(
                            path: 'edit',
                            // Sans les parametres (lien direct) : retour au detail.
                            redirect: (context, state) =>
                                state.extra is RequestFormArgs
                                ? null
                                : requestDetail(
                                    state.pathParameters['siteId']!,
                                    state.pathParameters['requestId']!,
                                  ),
                            builder: (context, state) {
                              final args = state.extra! as RequestFormArgs;
                              return RequestFormScreen(
                                siteId: state.pathParameters['siteId']!,
                                user: authBloc.state.user!,
                                repository: sl<MaterialsRepository>(),
                                zonesRepository: sl<ZonesRepository>(),
                                existing: args.existing,
                                initial: args.initial,
                                replacing: args.replacing,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: cash,
            builder: (context, state) => BlocProvider(
              create: (_) => CashBoxesCubit(
                repository: sl<CashRepository>(),
                userId: authBloc.state.user!.id,
              ),
              child: CashBoxesScreen(
                onOpen: (box) => context.push(cashBoxDetail(box.id)),
                onOpenAdvances: () => context.push(cashAdvances),
              ),
            ),
            routes: [
              GoRoute(
                path: ':cashBoxId',
                builder: (context, state) {
                  final cashBoxId = state.pathParameters['cashBoxId']!;
                  final user = authBloc.state.user!;
                  return BlocProvider(
                    create: (_) => CashBoxDetailCubit(
                      repository: sl<CashRepository>(),
                      cashBoxId: cashBoxId,
                      userId: user.id,
                    ),
                    child: CashBoxDetailScreen(
                      onNewExpense: () =>
                          context.push(newCashExpense(cashBoxId)),
                      onOpenExpense: (view) =>
                          context.push(cashExpenseDetail(cashBoxId, view.id)),
                      onNewReturn: () => context.push(newCashReturn(cashBoxId)),
                      onOpenTransfer: (view) =>
                          context.push(cashTransferDetail(cashBoxId, view.id)),
                    ),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) {
                      final cashBoxId = state.pathParameters['cashBoxId']!;
                      final user = authBloc.state.user!;
                      final args = state.extra is CashExpenseFormArgs
                          ? state.extra! as CashExpenseFormArgs
                          : null;
                      return FutureBuilder<CashBoxRow?>(
                        future: sl<AppDatabase>().cashBoxesDao.getById(
                          cashBoxId,
                        ),
                        builder: (context, snapshot) {
                          final box = snapshot.data;
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (box == null) {
                            return const SizedBox.shrink();
                          }
                          return CashExpenseFormScreen(
                            cashBoxId: cashBoxId,
                            siteId: box.siteId,
                            userId: user.id,
                            holderName: user.fullName,
                            repository: sl<CashRepository>(),
                            capture: sl<PhotoCapture>(),
                            files: sl<PhotoFiles>(
                              instanceName: 'cashPhotoFiles',
                            ),
                            initial: args?.initial,
                            replacing: args?.replacing,
                            categoriesRemote:
                                user.can(Permissions.cashCategoriesUpdate)
                                ? sl<CashCategoriesRemote>()
                                : null,
                          );
                        },
                      );
                    },
                  ),
                  GoRoute(
                    path: ':expenseId',
                    builder: (context, state) {
                      final cashBoxId = state.pathParameters['cashBoxId']!;
                      final expenseId = state.pathParameters['expenseId']!;
                      final user = authBloc.state.user!;
                      return BlocProvider(
                        create: (_) => CashExpenseDetailCubit(
                          repository: sl<CashRepository>(),
                          expenseId: expenseId,
                          userId: user.id,
                        ),
                        child: CashExpenseDetailScreen(
                          userId: user.id,
                          repository: sl<CashRepository>(),
                          capture: sl<PhotoCapture>(),
                          files: sl<PhotoFiles>(instanceName: 'cashPhotoFiles'),
                          viewer: sl<CashPhotoViewer>(),
                          onEdit: (view) => context.push(
                            editCashExpense(cashBoxId, expenseId),
                            extra: CashExpenseFormArgs(existing: view),
                          ),
                          onReview: (view) async {
                            final operation = await _firstCashExpenseToCheck(
                              user.id,
                              view,
                            );
                            if (operation != null && context.mounted) {
                              await context.push(review(operation.id));
                            }
                          },
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        // Sans la depense (lien direct) : retour au detail.
                        redirect: (context, state) =>
                            state.extra is CashExpenseFormArgs
                            ? null
                            : cashExpenseDetail(
                                state.pathParameters['cashBoxId']!,
                                state.pathParameters['expenseId']!,
                              ),
                        builder: (context, state) {
                          final cashBoxId = state.pathParameters['cashBoxId']!;
                          final args = state.extra! as CashExpenseFormArgs;
                          final existing = args.existing!;
                          final user = authBloc.state.user!;
                          return CashExpenseFormScreen(
                            cashBoxId: cashBoxId,
                            siteId: existing.row.siteId,
                            userId: user.id,
                            holderName: user.fullName,
                            repository: sl<CashRepository>(),
                            capture: sl<PhotoCapture>(),
                            files: sl<PhotoFiles>(
                              instanceName: 'cashPhotoFiles',
                            ),
                            existing: existing,
                            initial: args.initial,
                            replacing: args.replacing,
                            categoriesRemote:
                                user.can(Permissions.cashCategoriesUpdate)
                                ? sl<CashCategoriesRemote>()
                                : null,
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'new-return',
                    builder: (context, state) {
                      final cashBoxId = state.pathParameters['cashBoxId']!;
                      final user = authBloc.state.user!;
                      final args = state.extra is CashReturnFormArgs
                          ? state.extra! as CashReturnFormArgs
                          : null;
                      return FutureBuilder<CashBoxRow?>(
                        future: sl<AppDatabase>().cashBoxesDao.getById(
                          cashBoxId,
                        ),
                        builder: (context, snapshot) {
                          final box = snapshot.data;
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (box == null) {
                            return const SizedBox.shrink();
                          }
                          return CashReturnFormScreen(
                            cashBoxId: cashBoxId,
                            siteId: box.siteId,
                            userId: user.id,
                            repository: sl<CashRepository>(),
                            initial: args?.initial,
                            replacing: args?.replacing,
                          );
                        },
                      );
                    },
                  ),
                  GoRoute(
                    path: 'transfer/:transferId',
                    builder: (context, state) {
                      final transferId = state.pathParameters['transferId']!;
                      final user = authBloc.state.user!;
                      return BlocProvider(
                        create: (_) => CashTransferDetailCubit(
                          repository: sl<CashRepository>(),
                          transferId: transferId,
                          userId: user.id,
                        ),
                        child: CashTransferDetailScreen(
                          userId: user.id,
                          repository: sl<CashRepository>(),
                          onReview: (view) async {
                            final operation = await _firstCashTransferToCheck(
                              user.id,
                              view,
                            );
                            if (operation != null && context.mounted) {
                              await context.push(review(operation.id));
                            }
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: pending,
            builder: (context, state) => PendingOperationsScreen(
              userId: authBloc.state.user!.id,
              outbox: sl<OutboxRepository>(),
              onCorrect: (row) => switch (row.entity) {
                'zone' => context.push(newZone(row.siteId ?? ''), extra: row),
                // Le pointage se corrige sur son ecran, au jour concerne.
                attendanceEntity => context.push(
                  attendance(
                    row.siteId ?? '',
                    AttendanceOperation.tryParse(row)?.date,
                  ),
                ),
                _ => context.push(review(row.id)),
              },
              pendingFiles: sl<DeliveriesRepository>().watchPendingFiles(
                authBloc.state.user!.id,
              ),
              onAbandonFile: (file) =>
                  _abandonPhotoFile(context, authBloc.state.user!.id, file),
            ),
          ),
          GoRoute(
            path: '/review/:operationId',
            builder: (context, state) {
              final operationId =
                  int.tryParse(state.pathParameters['operationId']!) ?? -1;
              final userId = authBloc.state.user!.id;
              // Demande, livraison ou photo : chaque entite a son ecran « A verifier ».
              return FutureBuilder<OutboxRow?>(
                future: sl<AppDatabase>().outboxDao.getById(operationId),
                builder: (context, snapshot) {
                  final operation = snapshot.data;
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (operation != null &&
                      (operation.isCashExpenseOperation ||
                          operation.isCashTransferOperation ||
                          operation.isCashPhotoOperation)) {
                    return _cashReviewScreen(context, userId, operationId);
                  }
                  return operation != null &&
                          (operation.isDeliveryOperation ||
                              operation.isPhotoOperation)
                      ? _deliveryReviewScreen(context, userId, operationId)
                      : _reviewScreen(context, userId, operationId);
                },
              );
            },
          ),
          GoRoute(
            path: toOrder,
            builder: (context, state) => ToOrderScreen(
              remote: sl<OrdersRemote>(),
              onOrder: (requests, {required bySupplier}) =>
                  context.push<List<String>>(
                    orderRequests,
                    extra: OrderArgs(
                      requests: requests,
                      bySupplier: bySupplier,
                    ),
                  ),
            ),
            routes: [
              GoRoute(
                path: 'order',
                // Sans les demandes (lien direct) : retour a la liste.
                redirect: (context, state) =>
                    state.extra is OrderArgs ? null : toOrder,
                builder: (context, state) {
                  final args = state.extra! as OrderArgs;
                  return OrderScreen(
                    remote: sl<OrdersRemote>(),
                    requests: args.requests,
                    bySupplier: args.bySupplier,
                    withPrices: authBloc.state.user!.can(
                      Permissions.pricesView,
                    ),
                    onOpenPurchaseOrder: (siteId, id) =>
                        context.push(purchaseOrder(siteId, id)),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/purchase-orders/:siteId/:purchaseOrderId',
            builder: (context, state) => PurchaseOrderScreen(
              remote: sl<OrdersRemote>(),
              siteId: state.pathParameters['siteId']!,
              purchaseOrderId: state.pathParameters['purchaseOrderId']!,
            ),
          ),
          GoRoute(
            path: cashAdvances,
            builder: (context, state) =>
                CashAdvancesScreen(remote: sl<CashFollowRemote>()),
          ),
          GoRoute(
            path: cashFollow,
            builder: (context, state) => CashFollowScreen(
              remote: sl<CashFollowRemote>(),
              canControl: authBloc.state.user!.can(
                Permissions.cashExpensesControl,
              ),
              canOpen: authBloc.state.user!.can(Permissions.cashBoxesManage),
              onOpenAdvances: () => context.push(cashAdvances),
              onOpenBox: (boxId) => context.push(cashFollowBox(boxId)),
              onOpenExpense: (boxId, expenseId) =>
                  context.push(cashFollowExpense(boxId, expenseId)),
            ),
            routes: [
              GoRoute(
                path: ':cashBoxId',
                builder: (context, state) {
                  final cashBoxId = state.pathParameters['cashBoxId']!;
                  return CashFollowBoxScreen(
                    remote: sl<CashFollowRemote>(),
                    boxId: cashBoxId,
                    canManage: authBloc.state.user!.can(
                      Permissions.cashBoxesManage,
                    ),
                    userId: authBloc.state.user!.id,
                    onOpenExpense: (expenseId) =>
                        context.push(cashFollowExpense(cashBoxId, expenseId)),
                  );
                },
                routes: [
                  GoRoute(
                    path: ':expenseId',
                    builder: (context, state) => CashFollowExpenseScreen(
                      remote: sl<CashFollowRemote>(),
                      viewer: sl<CashPhotoViewer>(),
                      boxId: state.pathParameters['cashBoxId']!,
                      expenseId: state.pathParameters['expenseId']!,
                      userId: authBloc.state.user!.id,
                      canControl: authBloc.state.user!.can(
                        Permissions.cashExpensesControl,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: settings,
            builder: (context, state) => SettingsScreen(
              authRepository: sl<AuthRepository>(),
              onLogout: () => context.push(logout),
              onOpenUnits: () => context.push(units),
              onOpenProducts: () => context.push(products),
              onOpenSuppliers: () => context.push(suppliers),
            ),
          ),
          GoRoute(
            path: units,
            builder: (context, state) => UnitsScreen(remote: sl<UnitsRemote>()),
          ),
          // Catalogue, en ligne. Le prix est obligatoire sur la fiche : gerer un produit demande
          // aussi `Prices.View`, comme sur le web.
          GoRoute(
            path: products,
            builder: (context, state) {
              final user = authBloc.state.user!;
              final withPrices = user.can(Permissions.pricesView);
              return ProductsScreen(
                remote: sl<CatalogRemote>(),
                withPrices: withPrices,
                canCreate: withPrices && user.can(Permissions.productsCreate),
                canUpdate: withPrices && user.can(Permissions.productsUpdate),
                onEdit: (product) =>
                    context.push<bool>(productForm, extra: product),
                onChanged: () => unawaited(sl<SyncEngine>().run()),
              );
            },
            routes: [
              GoRoute(
                path: 'form',
                builder: (context, state) => ProductFormScreen(
                  remote: sl<CatalogRemote>(),
                  product: state.extra as CatalogProduct?,
                ),
              ),
            ],
          ),
          GoRoute(
            path: suppliers,
            builder: (context, state) {
              final user = authBloc.state.user!;
              return SuppliersScreen(
                remote: sl<CatalogRemote>(),
                showPhone: user.can(Permissions.supplierPhoneView),
                canCreate: user.can(Permissions.suppliersCreate),
                canUpdate: user.can(Permissions.suppliersUpdate),
                onEdit: (supplier) =>
                    context.push<bool>(supplierForm, extra: supplier),
                onChanged: () => unawaited(sl<SyncEngine>().run()),
              );
            },
            routes: [
              GoRoute(
                path: 'form',
                builder: (context, state) => SupplierFormScreen(
                  remote: sl<CatalogRemote>(),
                  canEditPhone: authBloc.state.user!.can(
                    Permissions.supplierPhoneView,
                  ),
                  supplier: state.extra as SupplierResponse?,
                ),
              ),
            ],
          ),
          GoRoute(path: logout, builder: (_, _) => const LogoutScreen()),
        ],
      ),
    ],
  );

  /// Formulaire « Recevoir » / « Livraison sans demande » / « Corriger la livraison ».
  static Widget _deliveryForm(
    BuildContext context,
    AuthUser user,
    String siteId, {
    RequestView? request,
    DeliveryView? existing,
    DeliveryDraft? initial,
    OutboxRow? replacing,
  }) => DeliveryFormScreen(
    siteId: siteId,
    user: user,
    deliveries: sl<DeliveriesRepository>(),
    materials: sl<MaterialsRepository>(),
    capture: sl<PhotoCapture>(),
    files: sl<PhotoFiles>(),
    request: request,
    existing: existing,
    initial: initial,
    replacing: replacing,
    onSeeDuplicate: (id) => context.push(deliveryDetail(siteId, id)),
  );

  /// « Receptionner » en 1 geste depuis le detail d'une demande livree.
  static Future<void> _receiveNow(
    BuildContext context,
    String userId,
    RequestView view,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await sl<MaterialsRepository>().receive(
      view: view,
      userId: userId,
      clientId: generateClientId(),
      label: requestOperationLabel(l10n, view.row),
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result == QueueResult.queued
              ? l10n.requestActionQueued
              : l10n.requestActionAlreadyQueued,
        ),
      ),
    );
  }

  /// « Abandonner » un fichier de photo refuse (apres confirmation de l'ecran).
  static Future<void> _abandonPhotoFile(
    BuildContext context,
    String userId,
    PendingPhotoFileRow file,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.photoAbandon),
        content: Text(l10n.photoAbandonBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.pendingAbandon),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final files = sl<PhotoFiles>();
    await sl<DeliveriesRepository>().abandonPhotoFile(
      ownerUserId: userId,
      file: file,
      deleteFile: (path) => files.delete(userId, path),
    );
  }

  /// Premiere saisie de la livraison [view] a verifier (refusee ou en conflit).
  static Future<OutboxRow?> _firstDeliveryToCheck(
    String userId,
    DeliveryView view,
  ) async {
    final operations = await sl<AppDatabase>().outboxDao.allFor(userId);
    for (final operation in operations) {
      final toCheck =
          operation.status == OutboxStatus.conflict ||
          operation.status == OutboxStatus.rejected;
      if (toCheck && operation.targetsDelivery(view.stored)) return operation;
    }
    return null;
  }

  /// Premiere saisie de [view] a verifier (refusee ou en conflit) du compte connecte.
  static Future<OutboxRow?> _firstToCheck(
    String userId,
    RequestView view,
  ) async {
    final operations = await sl<AppDatabase>().outboxDao.allFor(userId);
    for (final operation in operations) {
      final toCheck =
          operation.status == OutboxStatus.conflict ||
          operation.status == OutboxStatus.rejected;
      if (toCheck && operation.targets(view.stored)) return operation;
    }
    return null;
  }

  /// Premiere saisie de la depense [view] a verifier (refusee ou en conflit).
  static Future<OutboxRow?> _firstCashExpenseToCheck(
    String userId,
    CashExpenseView view,
  ) async {
    final operations = await sl<AppDatabase>().outboxDao.allFor(userId);
    for (final operation in operations) {
      final toCheck =
          operation.status == OutboxStatus.conflict ||
          operation.status == OutboxStatus.rejected;
      if (toCheck && operation.targetsExpense(view.stored)) return operation;
    }
    return null;
  }

  /// Premiere saisie de la remise [view] a verifier (refusee ou en conflit).
  static Future<OutboxRow?> _firstCashTransferToCheck(
    String userId,
    CashTransferView view,
  ) async {
    final operations = await sl<AppDatabase>().outboxDao.allFor(userId);
    for (final operation in operations) {
      final toCheck =
          operation.status == OutboxStatus.conflict ||
          operation.status == OutboxStatus.rejected;
      if (toCheck && operation.targetsTransfer(view.stored)) return operation;
    }
    return null;
  }

  /// Zones du chantier d'une saisie de la file d'envoi (vide si elle a disparu).
  static Stream<List<ZoneRow>> _zonesOf(int operationId) async* {
    final operation = await sl<AppDatabase>().outboxDao.getById(operationId);
    final siteId = operation?.siteId;
    if (siteId == null) {
      yield const [];
      return;
    }
    yield* sl<SitesRepository>().watchZones(siteId);
  }

  /// « A verifier » d'une livraison ou d'une photo : les choix ouvrent le formulaire, qui remplace
  /// la saisie refusee.
  static Widget _deliveryReviewScreen(
    BuildContext context,
    String userId,
    int operationId,
  ) {
    Future<void> openForm(DeliveryFormArgs args, String path) async {
      final done = await context.push<bool>(path, extra: args);
      if (done == true && context.mounted) context.pop();
    }

    return DeliveryReviewScreen(
      userId: userId,
      operationId: operationId,
      outbox: sl<OutboxRepository>(),
      deliveries: sl<DeliveriesRepository>(),
      onRedo: (delivery, draft, operation) => openForm(
        DeliveryFormArgs(
          existing: DeliveryView.plain(delivery),
          initial: draft,
          replacing: operation,
        ),
        editDelivery(delivery.siteId, delivery.id),
      ),
      onCorrectCreate: (draft, operation) => openForm(
        DeliveryFormArgs(initial: draft, replacing: operation),
        newDelivery(operation.siteId ?? ''),
      ),
    );
  }

  /// « A verifier » (caisse) : les choix ouvrent le formulaire, qui remplace la saisie refusee.
  static Widget _cashReviewScreen(
    BuildContext context,
    String userId,
    int operationId,
  ) {
    Future<void> openForm(Object args, String path) async {
      final done = await context.push<bool>(path, extra: args);
      if (done == true && context.mounted) context.pop();
    }

    return CashReviewScreen(
      userId: userId,
      operationId: operationId,
      outbox: sl<OutboxRepository>(),
      repository: sl<CashRepository>(),
      onRedoExpense: (expense, draft, operation) => openForm(
        CashExpenseFormArgs(
          existing: CashExpenseView.plain(expense),
          initial: draft,
          replacing: operation,
        ),
        editCashExpense(expense.cashBoxId, expense.id),
      ),
      onCorrectExpenseCreate: (draft, operation) => openForm(
        CashExpenseFormArgs(initial: draft, replacing: operation),
        newCashExpense(operation.cashBoxId ?? ''),
      ),
      onCorrectReturnCreate: (draft, operation) => openForm(
        CashReturnFormArgs(initial: draft, replacing: operation),
        newCashReturn(operation.cashBoxId ?? ''),
      ),
    );
  }

  /// « A verifier » : les choix ouvrent le formulaire, qui remplace la saisie refusee.
  static Widget _reviewScreen(
    BuildContext context,
    String userId,
    int operationId,
  ) {
    Future<void> openForm(RequestFormArgs args, String path) async {
      final done = await context.push<bool>(path, extra: args);
      if (done == true && context.mounted) context.pop();
    }

    return ConflictReviewScreen(
      userId: userId,
      operationId: operationId,
      outbox: sl<OutboxRepository>(),
      repository: sl<MaterialsRepository>(),
      zones: _zonesOf(operationId),
      onRedo: (request, draft, operation) async {
        final view = await sl<MaterialsRepository>()
            .watchRequest(request.id, userId)
            .first;
        if (view == null || !context.mounted) return;
        await openForm(
          RequestFormArgs(existing: view, initial: draft, replacing: operation),
          editRequest(request.siteId, request.id),
        );
      },
      onCreateNew: (draft, operation) => openForm(
        RequestFormArgs(initial: draft, replacing: operation),
        newRequest(operation.siteId ?? ''),
      ),
      onCorrectCreate: (draft, operation) => openForm(
        RequestFormArgs(initial: draft, replacing: operation),
        newRequest(operation.siteId ?? ''),
      ),
    );
  }
}
