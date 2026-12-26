import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/config/app_config.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';

/// Clients generes depuis `docs/api/openapi.json` (swagger_parser + retrofit, ADR 0006),
/// branches sur le [DioClient] : memes intercepteurs d'authentification et de langue.
///
/// Les appels doivent passer par [guard] pour que toute erreur ressorte en [ApiException].
class ApiClients {
  ApiClients({required AppConfig config, required DioClient dioClient})
    : auth = AuthClient(dioClient.dio, baseUrl: config.serverRootUrl),
      anonymousAuth = AuthClient(
        dioClient.bareDio,
        baseUrl: config.serverRootUrl,
      ),
      sync = SyncClient(dioClient.dio, baseUrl: config.serverRootUrl),
      sites = SitesClient(dioClient.dio, baseUrl: config.serverRootUrl),
      zones = ZonesClient(dioClient.dio, baseUrl: config.serverRootUrl),
      siteMembers = SiteMembersClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      reference = ReferenceClient(dioClient.dio, baseUrl: config.serverRootUrl),
      siteTypes = SiteTypesClient(dioClient.dio, baseUrl: config.serverRootUrl),
      users = UsersClient(dioClient.dio, baseUrl: config.serverRootUrl),
      materialSettings = MaterialSettingsClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashHolders = CashHoldersClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashBoxes = CashBoxesClient(dioClient.dio, baseUrl: config.serverRootUrl),
      crossSiteRequests = CrossSiteRequestsClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      orderSuggestions = OrderSuggestionsClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      purchaseOrders = PurchaseOrdersClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashAdvances = CashAdvancesClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashFundings = CashFundingsClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashReturns = CashReturnsClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashCategories = CashCategoriesClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashExpenses = CashExpensesClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashControl = CashControlClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      cashSettings = CashSettingsClient(
        dioClient.dio,
        baseUrl: config.serverRootUrl,
      ),
      suppliers = SuppliersClient(dioClient.dio, baseUrl: config.serverRootUrl),
      workTasks = WorkTasksClient(dioClient.dio, baseUrl: config.serverRootUrl),
      tiers = TiersClient(dioClient.dio, baseUrl: config.serverRootUrl),
      siteTiers = SiteTiersClient(dioClient.dio, baseUrl: config.serverRootUrl),
      trades = TradesClient(dioClient.dio, baseUrl: config.serverRootUrl),
      roomTypes = RoomTypesClient(dioClient.dio, baseUrl: config.serverRootUrl),
      units = UnitsClient(dioClient.dio, baseUrl: config.serverRootUrl);

  /// Routes authentifiees : `me`, `logout`, `change-password`, langue.
  final AuthClient auth;

  /// Routes **anonymes** (`login`, `refresh`) : client nu, sans Bearer ni rejeu apres 401.
  final AuthClient anonymousAuth;
  final SyncClient sync;
  final SitesClient sites;
  final ZonesClient zones;

  /// Types de local (liste et creation d'un nouveau type depuis « Ajouter une zone »).
  final RoomTypesClient roomTypes;

  /// Unites de mesure : libelles lus par tous, modifies avec `Units.Update`.
  final UnitsClient units;
  final SiteMembersClient siteMembers;
  final ReferenceClient reference;
  final SiteTypesClient siteTypes;
  final UsersClient users;

  /// Reglages des demandes de materiaux (`GET /settings/materials`).
  final MaterialSettingsClient materialSettings;

  /// Suivi des caisses par la direction (en ligne seulement).
  final CashHoldersClient cashHolders;
  final CashBoxesClient cashBoxes;

  /// Categories de depense (gestion en ligne : ajout, modification, desactivation).
  final CashCategoriesClient cashCategories;
  final CashExpensesClient cashExpenses;
  final CrossSiteRequestsClient crossSiteRequests;
  final OrderSuggestionsClient orderSuggestions;
  final PurchaseOrdersClient purchaseOrders;
  final CashAdvancesClient cashAdvances;
  final CashFundingsClient cashFundings;
  final CashReturnsClient cashReturns;
  final CashControlClient cashControl;

  /// Reglages de la caisse (`GET /settings/cash`).
  final CashSettingsClient cashSettings;

  /// Fournisseurs : seule la lecture d'un fournisseur sert au telephone (numero a l'appel,
  /// en ligne, jamais stocke).
  final SuppliersClient suppliers;

  /// Equipe (en ligne seulement) : travaux par zone, ouvriers, metiers.
  final WorkTasksClient workTasks;
  final TiersClient tiers;
  final SiteTiersClient siteTiers;
  final TradesClient trades;

  /// Execute un appel genere et convertit toute erreur en [ApiException].
  static Future<T> guard<T>(Future<T> Function() call) => DioClient.guard(call);
}
