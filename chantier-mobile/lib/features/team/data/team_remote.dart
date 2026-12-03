import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/sites/data/sync_decoder.dart';
import 'package:chantier_mobile/features/team/domain/zone_structure.dart';

/// Equipe du chantier : ouvriers, metiers et travaux par zone.
///
/// **En ligne seulement** : ces donnees ne font pas partie de la synchronisation hors ligne
/// (le serveur ne les expose que par l'API REST). Toute methode leve une `ApiException` typee
/// (reseau, droit, regle metier) que l'ecran traduit par son `code`.
abstract interface class TeamRemote {
  /// Surface (m²) de chaque zone du chantier, par identifiant de zone (absente si inconnue).
  Future<Map<String, double>> zoneAreas(String siteId);

  /// Cree d'un coup une structure de zones (etages, appartements, chambres...) sous [parentId], ou
  /// sous le bloc [block] (cree s'il n'existe pas). `clientId` rend l'appel idempotent : un renvoi
  /// ne cree rien. Renvoie les zones creees, pretes a ranger dans la base locale.
  Future<List<ZoneRow>> createStructure({
    required String siteId,
    required String clientId,
    required List<ZoneLevelSpec> levels,
    String? parentId,
    String? block,
  });

  /// Copie [zoneId] avec tout son contenu : un bloc sous le nom [block], une sous-zone a cote de
  /// l'originale ([count] copies, cote [elevation] facultative). `clientId` rend l'appel
  /// idempotent. Renvoie les zones creees, pretes a ranger dans la base locale.
  Future<List<ZoneRow>> duplicateZone({
    required String siteId,
    required String zoneId,
    required String clientId,
    String? block,
    int? count,
    double? elevation,
  });

  /// Supprime une zone et son contenu avant que le travail commence (422 `ZONE_UTILISEE` sinon :
  /// on archive).
  Future<void> deleteZone(String siteId, String zoneId);

  /// Types de local du serveur (actifs et inactifs : les zones gardent un type desactive).
  Future<List<RoomTypeName>> roomTypes();

  /// Cree un type de local (422 `TYPE_LOCAL_EXISTANT` si le nom existe deja).
  Future<RoomTypeName> createRoomType({required String nameFr, String? nameAr});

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
  Future<List<ZoneRow>> createStructure({
    required String siteId,
    required String clientId,
    required List<ZoneLevelSpec> levels,
    String? parentId,
    String? block,
  }) async {
    final result = await ApiClients.guard(
      () => _clients.zones.zonesCreateStructure(
        siteId: siteId,
        body: CreateZoneStructureRequest(
          clientId: clientId,
          parentId: parentId,
          block: block?.trim(),
          levels: [
            for (final level in levels)
              ZoneLevelRequest(
                roomType: level.roomType,
                count: level.count,
                startNumber: level.startNumber,
                area: level.area,
                elevationStart: level.elevationStart,
                elevationStep: level.elevationStep,
              ),
          ],
        ),
      ),
    );
    return [for (final zone in result.zones) decodeZoneResource(zone.toJson())];
  }

  @override
  Future<List<ZoneRow>> duplicateZone({
    required String siteId,
    required String zoneId,
    required String clientId,
    String? block,
    int? count,
    double? elevation,
  }) async {
    final result = await ApiClients.guard(
      () => _clients.zones.zonesDuplicate(
        siteId: siteId,
        zoneId: zoneId,
        body: DuplicateZoneRequest(
          clientId: clientId,
          block: block?.trim(),
          count: count,
          elevation: elevation,
        ),
      ),
    );
    return [for (final zone in result.zones) decodeZoneResource(zone.toJson())];
  }

  @override
  Future<void> deleteZone(String siteId, String zoneId) => ApiClients.guard(
    () => _clients.zones.zonesDelete(siteId: siteId, zoneId: zoneId),
  );

  static RoomTypeName _roomType(RoomTypeResponse type) => RoomTypeName(
    code: type.code,
    nameFr: type.nameFr,
    nameAr: type.nameAr,
    isActive: type.isActive,
  );

  @override
  Future<List<RoomTypeName>> roomTypes() async => [
    for (final type in (await ApiClients.guard(
      () => _clients.roomTypes.roomTypesList(includeInactive: true),
    )).items)
      _roomType(type),
  ];

  @override
  Future<RoomTypeName> createRoomType({
    required String nameFr,
    String? nameAr,
  }) async {
    final ar = nameAr?.trim();
    return _roomType(
      await ApiClients.guard(
        () => _clients.roomTypes.roomTypesCreate(
          body: CreateRoomTypeRequest(
            nameFr: nameFr.trim(),
            nameAr: ar == null || ar.isEmpty ? null : ar,
          ),
        ),
      ),
    );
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
