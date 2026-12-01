// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_role_request.dart';
import '../models/items_response_of_permission_response.dart';
import '../models/items_response_of_role_response.dart';
import '../models/role_response.dart';
import '../models/update_role_request.dart';

part 'roles_client.g.dart';

@RestApi()
abstract class RolesClient {
  factory RolesClient(Dio dio, {String? baseUrl}) = _RolesClient;

  /// Tous les rôles avec leurs permissions et leur nombre de comptes.
  @GET('/api/v1/roles')
  Future<ItemsResponseOfRoleResponse> rolesList();

  /// Créer un rôle. 422 `ROLE_EXISTANT`.
  @POST('/api/v1/roles')
  Future<RoleResponse> rolesCreate({@Body() required CreateRoleRequest body});

  /// Catalogue des permissions connues de l'application.
  @GET('/api/v1/roles/permissions')
  Future<ItemsResponseOfPermissionResponse> rolesPermissions();

  /// Modifier la description et les permissions d'un rôle. 422 `ROLE_VERROUILLE`.
  @PUT('/api/v1/roles/{roleId}')
  Future<RoleResponse> rolesUpdate({
    @Path('roleId') required String roleId,
    @Body() required UpdateRoleRequest body,
  });
}
