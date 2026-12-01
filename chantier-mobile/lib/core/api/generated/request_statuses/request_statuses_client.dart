// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_sub_status_request.dart';
import '../models/request_status.dart';
import '../models/request_status_catalog_response.dart';
import '../models/request_status_setting_request.dart';
import '../models/request_status_setting_response.dart';
import '../models/request_sub_status_response.dart';
import '../models/update_sub_status_request.dart';

part 'request_statuses_client.g.dart';

@RestApi()
abstract class RequestStatusesClient {
  factory RequestStatusesClient(Dio dio, {String? baseUrl}) =
      _RequestStatusesClient;

  /// Statuts système personnalisés et sous-statuts, dans l'ordre du flux.
  ///
  /// [includeInactive] - Inclure les sous-statuts désactivés.
  @GET('/api/v1/request-statuses')
  Future<RequestStatusCatalogResponse> requestStatusesGet({
    @Query('includeInactive') bool? includeInactive = false,
  });

  /// Créer un sous-statut. 422 `SOUS_STATUT_EXISTANT`.
  @POST('/api/v1/request-statuses/sub-statuses')
  Future<RequestSubStatusResponse> requestStatusesCreate({
    @Body() required CreateSubStatusRequest body,
  });

  /// Supprimer un sous-statut qu'aucune demande ne porte. 422 `SOUS_STATUT_UTILISE`. Idempotent.
  @DELETE('/api/v1/request-statuses/sub-statuses/{subStatusId}')
  Future<void> requestStatusesDelete({
    @Path('subStatusId') required String subStatusId,
  });

  /// Modifier un sous-statut (son statut système ne change pas). 409 si la version est périmée.
  @PUT('/api/v1/request-statuses/sub-statuses/{subStatusId}')
  Future<RequestSubStatusResponse> requestStatusesUpdate({
    @Path('subStatusId') required String subStatusId,
    @Body() required UpdateSubStatusRequest body,
  });

  /// Réactiver un sous-statut. Idempotent.
  @POST('/api/v1/request-statuses/sub-statuses/{subStatusId}/activate')
  Future<RequestSubStatusResponse> requestStatusesActivate({
    @Path('subStatusId') required String subStatusId,
  });

  /// Désactiver : n'est plus proposé, les demandes qui le portent le gardent. Idempotent.
  @POST('/api/v1/request-statuses/sub-statuses/{subStatusId}/deactivate')
  Future<RequestSubStatusResponse> requestStatusesDeactivate({
    @Path('subStatusId') required String subStatusId,
  });

  /// Choisir le libellé et la couleur d'un statut système ; une valeur vide revient à l'origine.
  @PUT('/api/v1/request-statuses/{status}')
  Future<RequestStatusSettingResponse> requestStatusesSaveSetting({
    @Path('status') required RequestStatus status,
    @Body() required RequestStatusSettingRequest body,
  });
}
