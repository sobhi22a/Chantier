// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_site_type_request.dart';
import '../models/items_response_of_site_type_response.dart';
import '../models/site_type_response.dart';
import '../models/update_site_type_request.dart';

part 'site_types_client.g.dart';

@RestApi()
abstract class SiteTypesClient {
  factory SiteTypesClient(Dio dio, {String? baseUrl}) = _SiteTypesClient;

  /// Types d'ouvrage triés par nom, « Autre » en dernier.
  ///
  /// [includeInactive] - Inclure les types désactivés.
  @GET('/api/v1/site-types')
  Future<ItemsResponseOfSiteTypeResponse> siteTypesList({
    @Query('includeInactive') bool? includeInactive = false,
  });

  /// Créer un type d'ouvrage. 422 `TYPE_OUVRAGE_EXISTANT`.
  @POST('/api/v1/site-types')
  Future<SiteTypeResponse> siteTypesCreate({
    @Body() required CreateSiteTypeRequest body,
  });

  /// Supprimer un type ajouté qu'aucun chantier n'utilise. 422 `TYPE_OUVRAGE_UTILISE`. Idempotent.
  @DELETE('/api/v1/site-types/{siteTypeId}')
  Future<void> siteTypesDelete({
    @Path('siteTypeId') required String siteTypeId,
  });

  /// Renommer un type d'ouvrage.
  @PUT('/api/v1/site-types/{siteTypeId}')
  Future<SiteTypeResponse> siteTypesUpdate({
    @Path('siteTypeId') required String siteTypeId,
    @Body() required UpdateSiteTypeRequest body,
  });

  /// Réactiver un type d'ouvrage. Idempotent.
  @POST('/api/v1/site-types/{siteTypeId}/activate')
  Future<SiteTypeResponse> siteTypesActivate({
    @Path('siteTypeId') required String siteTypeId,
  });

  /// Désactiver : n'est plus proposé, les chantiers le gardent. 422 `TYPE_OUVRAGE_UTILISE` pour « Autre ». Idempotent.
  @POST('/api/v1/site-types/{siteTypeId}/deactivate')
  Future<SiteTypeResponse> siteTypesDeactivate({
    @Path('siteTypeId') required String siteTypeId,
  });
}
