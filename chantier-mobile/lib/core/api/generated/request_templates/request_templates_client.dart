// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_request_template_request.dart';
import '../models/request_template_response.dart';

part 'request_templates_client.g.dart';

@RestApi()
abstract class RequestTemplatesClient {
  factory RequestTemplatesClient(Dio dio, {String? baseUrl}) =
      _RequestTemplatesClient;

  /// Tous les modèles, par nom.
  @GET('/api/v1/request-templates')
  Future<List<RequestTemplateResponse>> requestTemplatesList();

  /// Enregistrer un modèle. 422 `MODELE_EXISTANT`, ou la règle de la ligne refusée.
  @POST('/api/v1/request-templates')
  Future<RequestTemplateResponse> requestTemplatesCreate({
    @Body() required CreateRequestTemplateRequest body,
  });

  /// Supprimer un modèle ; déjà supprimé : 204.
  @DELETE('/api/v1/request-templates/{templateId}')
  Future<void> requestTemplatesDelete({
    @Path('templateId') required String templateId,
  });
}
