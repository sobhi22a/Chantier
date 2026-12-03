import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';

/// Equipe du chantier : ouvriers, metiers et travaux par zone.
///
/// **En ligne seulement** : ces donnees ne font pas partie de la synchronisation hors ligne
/// (le serveur ne les expose que par l'API REST). Toute methode leve une `ApiException` typee
/// (reseau, droit, regle metier) que l'ecran traduit par son `code`.
abstract interface class TeamRemote {
  /// Surface (m²) de chaque zone du chantier, par identifiant de zone (absente si inconnue).
  Future<Map<String, double>> zoneAreas(String siteId);

  /// Qui travaille sur chaque zone (travaux non annules).
  Future<List<ZoneWorkerResponse>> zoneWorkers(String siteId);

  /// Ouvriers deja affectes au chantier.
  Future<List<SiteTierResponse>> siteWorkers(String siteId);

  /// Annuaire des ouvriers actifs (recherche cote serveur) : ceux que l'on peut recruter.
  Future<List<TierResponse>> directory({String? query});

  Future<List<TradeResponse>> trades();

  /// Cree un ouvrier ; `clientId` rend l'appel idempotent.
  Future<TierResponse> createWorker({
    required String clientId,
    required String fullName,
    required List<String> tradeIds,
    String? phone,
  });

  /// Affecte (ou re-affecte, idempotent) un ouvrier au chantier.
  Future<SiteTierResponse> assignToSite(String siteId, String tierId);

  Future<void> removeFromSite(String siteId, String tierId);

  /// Confie un travail a un ouvrier sur une zone (une tache par zone).
  Future<void> assignTask({
    required String siteId,
    required String clientId,
    required String tierId,
    required String tradeId,
    required String zoneId,
    required MeasureUnit unit,
    required double quantity,
    required DateTime plannedDate,
  });

  Future<void> setProgress(String siteId, String taskId, int progress);

  Future<void> complete(String siteId, String taskId, DateTime completedOn);
}

class TeamRemoteSource implements TeamRemote {
  TeamRemoteSource(this._clients, this._http);

  final ApiClients _clients;

  /// Pour les corps portant une **date seule** (`AAAA-MM-JJ`) : les modeles generes
  /// ecrivent un `DateTime` complet, que le serveur refuse pour une date.
  final DioClient _http;

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Future<Map<String, double>> zoneAreas(String siteId) async {
    final areas = <String, double>{};
    String? cursor;
    // Au plus 10 pages de 200 : la surface est un plus, jamais bloquante.
    for (var page = 0; page < 10; page++) {
      final result = await ApiClients.guard(
        () => _clients.zones.zonesList(
          siteId: siteId,
          pageSize: 200,
          cursor: cursor,
        ),
      );
      for (final zone in result.items) {
        final area = zone.area;
        if (area != null) areas[zone.id] = area;
      }
      cursor = result.nextCursor;
      if (cursor == null) break;
    }
    return areas;
  }

  @override
  Future<List<ZoneWorkerResponse>> zoneWorkers(String siteId) async =>
      (await ApiClients.guard(
        () => _clients.workTasks.workTasksZoneWorkers(siteId: siteId),
      )).items;

  @override
  Future<List<SiteTierResponse>> siteWorkers(String siteId) async =>
      (await ApiClients.guard(
        () => _clients.siteTiers.siteTiersList(siteId: siteId),
      )).items;

  @override
  Future<List<TierResponse>> directory({String? query}) async {
    final q = query?.trim();
    return (await ApiClients.guard(
      () => _clients.tiers.tiersList(
        q: q == null || q.isEmpty ? null : q,
        isActive: true,
        pageSize: 50,
      ),
    )).items;
  }

  @override
  Future<List<TradeResponse>> trades() async => (await ApiClients.guard(
    () => _clients.trades.tradesList(),
  )).items.where((trade) => trade.isActive).toList();

  @override
  Future<TierResponse> createWorker({
    required String clientId,
    required String fullName,
    required List<String> tradeIds,
    String? phone,
  }) => ApiClients.guard(
    () => _clients.tiers.tiersCreate(
      body: CreateTierRequest(
        clientId: clientId,
        fullName: fullName.trim(),
        tradeIds: tradeIds,
        phone: phone == null || phone.trim().isEmpty ? null : phone.trim(),
      ),
    ),
  );

  @override
  Future<SiteTierResponse> assignToSite(String siteId, String tierId) =>
      ApiClients.guard(
        () =>
            _clients.siteTiers.siteTiersAssign(siteId: siteId, tierId: tierId),
      );

  @override
  Future<void> removeFromSite(String siteId, String tierId) => ApiClients.guard(
    () => _clients.siteTiers.siteTiersRemove(siteId: siteId, tierId: tierId),
  );

  @override
  Future<void> assignTask({
    required String siteId,
    required String clientId,
    required String tierId,
    required String tradeId,
    required String zoneId,
    required MeasureUnit unit,
    required double quantity,
    required DateTime plannedDate,
  }) async {
    await _http.post<Object?>(
      '/sites/$siteId/tasks',
      data: {
        'tierId': tierId,
        'tradeId': tradeId,
        'unit': unit.json,
        'plannedDate': _dateOnly(plannedDate),
        'lines': [
          {'clientId': clientId, 'zoneId': zoneId, 'quantity': quantity},
        ],
      },
    );
  }

  @override
  Future<void> setProgress(String siteId, String taskId, int progress) async {
    await ApiClients.guard(
      () => _clients.workTasks.workTasksProgress(
        siteId: siteId,
        taskId: taskId,
        body: TaskProgressBody(progress: progress),
      ),
    );
  }

  @override
  Future<void> complete(
    String siteId,
    String taskId,
    DateTime completedOn,
  ) async {
    await _http.post<Object?>(
      '/sites/$siteId/tasks/$taskId/complete',
      data: {'completedOn': _dateOnly(completedOn)},
    );
  }
}
