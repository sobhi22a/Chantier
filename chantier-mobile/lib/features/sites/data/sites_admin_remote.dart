import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';

/// Gestion des chantiers, des personnes affectees et des types d'ouvrage, **en ligne seulement**
/// (parite avec le back-office, M-3). Apres un changement, la synchronisation remet la base locale
/// a jour. Les dates partent en `yyyy-MM-dd` : le client genere enverrait un ISO complet, refuse.
abstract class SitesAdminRemote {
  Future<List<WilayaResponse>> wilayas();
  Future<List<CommuneResponse>> communes(String wilayaCode);
  Future<String?> suggestCode({required String type, String? name});

  /// Chantier lu en ligne : donne `version` et, avec `ContractAmount.View`, le montant du marche.
  Future<SiteResponse> site(String siteId);

  Future<SiteResponse> createSite(SiteInput input, {required String code});
  Future<SiteResponse> updateSite(
    String siteId,
    SiteInput input, {
    required String version,
    required bool withAmount,
  });
  Future<SiteResponse> archiveSite(String siteId);
  Future<SiteResponse> restoreSite(String siteId);

  Future<List<SiteMemberResponse>> members(String siteId);
  Future<List<UserResponse>> activeUsers({String? query});
  Future<void> assignMember(String siteId, String userId);
  Future<void> removeMember(String siteId, String userId);

  Future<List<SiteTypeResponse>> siteTypes({required bool includeInactive});
  Future<SiteTypeResponse> createSiteType({
    required String nameFr,
    String? nameAr,
  });
  Future<SiteTypeResponse> updateSiteType(
    String id, {
    required String version,
    required String nameFr,
    String? nameAr,
  });
  Future<SiteTypeResponse> activateSiteType(String id);
  Future<SiteTypeResponse> deactivateSiteType(String id);
  Future<void> deleteSiteType(String id);
}

/// Champs d'un chantier saisis dans le formulaire (le code se donne a la creation seulement).
class SiteInput {
  const SiteInput({
    required this.name,
    required this.type,
    required this.wilaya,
    required this.commune,
    required this.owner,
    this.nameAr,
    this.contractNumber,
    this.contractAmount,
    this.delayDays,
    this.odsDate,
    this.latitude,
    this.longitude,
  });

  final String name;
  final String? nameAr;
  final String type;
  final String wilaya;
  final String commune;
  final String owner;
  final String? contractNumber;
  final double? contractAmount;
  final int? delayDays;
  final DateTime? odsDate;
  final double? latitude;
  final double? longitude;
}

class SitesAdminRemoteSource implements SitesAdminRemote {
  SitesAdminRemoteSource(this._clients, this._http);

  final ApiClients _clients;
  final DioClient _http;

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  Map<String, Object?> _body(SiteInput input) => {
    'name': input.name.trim(),
    'nameAr': _blankToNull(input.nameAr),
    'type': input.type,
    'wilaya': input.wilaya.trim(),
    'commune': input.commune.trim(),
    'owner': input.owner.trim(),
    'contractNumber': _blankToNull(input.contractNumber),
    'delayDays': input.delayDays,
    'odsDate': input.odsDate == null ? null : _dateOnly(input.odsDate!),
    'latitude': input.latitude,
    'longitude': input.longitude,
  };

  @override
  Future<List<WilayaResponse>> wilayas() =>
      ApiClients.guard(_clients.reference.referenceWilayas);

  @override
  Future<List<CommuneResponse>> communes(String wilayaCode) => ApiClients.guard(
    () => _clients.reference.referenceCommunes(code: wilayaCode),
  );

  @override
  Future<String?> suggestCode({required String type, String? name}) async =>
      (await ApiClients.guard(
        () => _clients.sites.sitesSuggestCode(type: type, name: name),
      )).code;

  @override
  Future<SiteResponse> site(String siteId) =>
      ApiClients.guard(() => _clients.sites.sitesGet(siteId: siteId));

  @override
  Future<SiteResponse> createSite(
    SiteInput input, {
    required String code,
  }) async {
    final response = await _http.post<Map<String, dynamic>>(
      '/sites',
      data: {
        'code': code.trim(),
        ..._body(input),
        'contractAmount': input.contractAmount,
      },
    );
    return SiteResponse.fromJson(response.data!);
  }

  @override
  Future<SiteResponse> updateSite(
    String siteId,
    SiteInput input, {
    required String version,
    required bool withAmount,
  }) async {
    // Sans `ContractAmount.View`, le montant (inconnu de l'utilisateur) n'est pas envoye.
    final response = await _http.put<Map<String, dynamic>>(
      '/sites/$siteId',
      data: {
        'version': version,
        ..._body(input),
        if (withAmount) 'contractAmount': input.contractAmount,
      },
    );
    return SiteResponse.fromJson(response.data!);
  }

  @override
  Future<SiteResponse> archiveSite(String siteId) =>
      ApiClients.guard(() => _clients.sites.sitesArchive(siteId: siteId));

  @override
  Future<SiteResponse> restoreSite(String siteId) =>
      ApiClients.guard(() => _clients.sites.sitesRestore(siteId: siteId));

  @override
  Future<List<SiteMemberResponse>> members(String siteId) async =>
      (await ApiClients.guard(
        () => _clients.siteMembers.siteMembersList(siteId: siteId),
      )).items;

  @override
  Future<List<UserResponse>> activeUsers({String? query}) async =>
      (await ApiClients.guard(
        () => _clients.users.usersList(
          q: _blankToNull(query),
          isActive: true,
          pageSize: 50,
        ),
      )).items;

  @override
  Future<void> assignMember(String siteId, String userId) => ApiClients.guard(
    () =>
        _clients.siteMembers.siteMembersAssign(siteId: siteId, userId: userId),
  );

  @override
  Future<void> removeMember(String siteId, String userId) => ApiClients.guard(
    () =>
        _clients.siteMembers.siteMembersRemove(siteId: siteId, userId: userId),
  );

  @override
  Future<List<SiteTypeResponse>> siteTypes({
    required bool includeInactive,
  }) async => (await ApiClients.guard(
    () => _clients.siteTypes.siteTypesList(includeInactive: includeInactive),
  )).items;

  @override
  Future<SiteTypeResponse> createSiteType({
    required String nameFr,
    String? nameAr,
  }) => ApiClients.guard(
    () => _clients.siteTypes.siteTypesCreate(
      body: CreateSiteTypeRequest(
        nameFr: nameFr.trim(),
        nameAr: _blankToNull(nameAr),
      ),
    ),
  );

  @override
  Future<SiteTypeResponse> updateSiteType(
    String id, {
    required String version,
    required String nameFr,
    String? nameAr,
  }) => ApiClients.guard(
    () => _clients.siteTypes.siteTypesUpdate(
      siteTypeId: id,
      body: UpdateSiteTypeRequest(
        version: version,
        nameFr: nameFr.trim(),
        nameAr: _blankToNull(nameAr),
      ),
    ),
  );

  @override
  Future<SiteTypeResponse> activateSiteType(String id) => ApiClients.guard(
    () => _clients.siteTypes.siteTypesActivate(siteTypeId: id),
  );

  @override
  Future<SiteTypeResponse> deactivateSiteType(String id) => ApiClients.guard(
    () => _clients.siteTypes.siteTypesDeactivate(siteTypeId: id),
  );

  @override
  Future<void> deleteSiteType(String id) => ApiClients.guard(
    () => _clients.siteTypes.siteTypesDelete(siteTypeId: id),
  );
}
