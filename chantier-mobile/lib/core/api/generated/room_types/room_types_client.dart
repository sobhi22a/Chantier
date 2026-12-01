// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_room_type_request.dart';
import '../models/items_response_of_room_type_response.dart';
import '../models/room_type_response.dart';
import '../models/update_room_type_request.dart';

part 'room_types_client.g.dart';

@RestApi()
abstract class RoomTypesClient {
  factory RoomTypesClient(Dio dio, {String? baseUrl}) = _RoomTypesClient;

  /// Types de local triés par nom, « Autre » en dernier.
  ///
  /// [includeInactive] - Inclure les types désactivés.
  @GET('/api/v1/room-types')
  Future<ItemsResponseOfRoomTypeResponse> roomTypesList({
    @Query('includeInactive') bool? includeInactive = false,
  });

  /// Créer un type de local. 422 `TYPE_LOCAL_EXISTANT`.
  @POST('/api/v1/room-types')
  Future<RoomTypeResponse> roomTypesCreate({
    @Body() required CreateRoomTypeRequest body,
  });

  /// Supprimer un type ajouté qu'aucune zone n'utilise. 422 `TYPE_LOCAL_UTILISE`. Idempotent.
  @DELETE('/api/v1/room-types/{roomTypeId}')
  Future<void> roomTypesDelete({
    @Path('roomTypeId') required String roomTypeId,
  });

  /// Renommer un type de local.
  @PUT('/api/v1/room-types/{roomTypeId}')
  Future<RoomTypeResponse> roomTypesUpdate({
    @Path('roomTypeId') required String roomTypeId,
    @Body() required UpdateRoomTypeRequest body,
  });

  /// Réactiver un type de local. Idempotent.
  @POST('/api/v1/room-types/{roomTypeId}/activate')
  Future<RoomTypeResponse> roomTypesActivate({
    @Path('roomTypeId') required String roomTypeId,
  });

  /// Désactiver : n'est plus proposé, les zones le gardent. 422 `TYPE_LOCAL_UTILISE` pour « Autre ». Idempotent.
  @POST('/api/v1/room-types/{roomTypeId}/deactivate')
  Future<RoomTypeResponse> roomTypesDeactivate({
    @Path('roomTypeId') required String roomTypeId,
  });
}
