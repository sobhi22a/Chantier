// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/items_response_of_site_tier_response.dart';
import '../models/site_tier_response.dart';

part 'site_tiers_client.g.dart';

@RestApi()
abstract class SiteTiersClient {
  factory SiteTiersClient(Dio dio, {String? baseUrl}) = _SiteTiersClient;

  /// Personnes affectées au chantier avec leurs métiers.
  @GET('/api/v1/sites/{siteId}/tiers')
  Future<ItemsResponseOfSiteTierResponse> siteTiersList({
    @Path('siteId') required String siteId,
  });

  /// Retirer une personne du chantier. Idempotent. 422 `CHANTIER_ARCHIVE`.
  @DELETE('/api/v1/sites/{siteId}/tiers/{tierId}')
  Future<void> siteTiersRemove({
    @Path('siteId') required String siteId,
    @Path('tierId') required String tierId,
  });

  /// Affecter une personne. 201 si créée, 200 si elle l'était déjà. 422 `TIERS_INACTIF`, `CHANTIER_ARCHIVE`.
  @PUT('/api/v1/sites/{siteId}/tiers/{tierId}')
  Future<SiteTierResponse> siteTiersAssign({
    @Path('siteId') required String siteId,
    @Path('tierId') required String tierId,
  });
}
