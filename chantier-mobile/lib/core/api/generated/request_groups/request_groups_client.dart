// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_request_group_request.dart';
import '../models/request_group_response.dart';

part 'request_groups_client.g.dart';

@RestApi()
abstract class RequestGroupsClient {
  factory RequestGroupsClient(Dio dio, {String? baseUrl}) =
      _RequestGroupsClient;

  /// Signaler plusieurs besoins d'un coup, sous un seul numéro. Tout ou rien : la moindre ligne refusée refuse la demande, sans consommer de numéro.
  /// (`errors` : `lines[i]` avec son code, ou `lines[i].champ`). Un même `clientId` renvoyé donne 200 et la même demande.
  @POST('/api/v1/sites/{siteId}/request-groups')
  Future<RequestGroupResponse> requestGroupsCreate({
    @Path('siteId') required String siteId,
    @Body() required CreateRequestGroupRequest body,
  });
}
