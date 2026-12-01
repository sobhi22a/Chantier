// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_user_request.dart';
import '../models/paged_result_of_user_response.dart';
import '../models/update_user_request.dart';
import '../models/user_credentials_response.dart';
import '../models/user_response.dart';

part 'users_client.g.dart';

@RestApi()
abstract class UsersClient {
  factory UsersClient(Dio dio, {String? baseUrl}) = _UsersClient;

  /// Comptes, avec recherche, filtres et pagination avec total.
  ///
  /// [q] - Recherche dans le nom complet et l'identifiant.
  ///
  /// [roleName] - Limiter à un rôle.
  ///
  /// [isActive] - Limiter aux comptes actifs (`true`) ou désactivés (`false`).
  ///
  /// [sort] - `fullName` (défaut), `-fullName`, `userName`, `-userName`, `createdAt`, `-createdAt`.
  ///
  /// [page] - Numéro de page, à partir de 1.
  ///
  /// [pageSize] - Taille de page (1 à 200).
  @GET('/api/v1/users')
  Future<PagedResultOfUserResponse> usersList({
    @Query('page') int? page = 1,
    @Query('pageSize') int? pageSize = 50,
    @Query('q') String? q,
    @Query('roleName') String? roleName,
    @Query('isActive') bool? isActive,
    @Query('sort') String? sort,
  });

  /// Créer un compte. Le mot de passe provisoire n'est montré qu'ici. 422 `IDENTIFIANT_EXISTANT`.
  @POST('/api/v1/users')
  Future<UserCredentialsResponse> usersCreate({
    @Body() required CreateUserRequest body,
  });

  /// Un compte.
  @GET('/api/v1/users/{userId}')
  Future<UserResponse> usersGet({@Path('userId') required String userId});

  /// Modifier un compte et son rôle. 422 `DERNIER_ADMINISTRATEUR`.
  @PUT('/api/v1/users/{userId}')
  Future<UserResponse> usersUpdate({
    @Path('userId') required String userId,
    @Body() required UpdateUserRequest body,
  });

  /// Réactiver un compte désactivé. Idempotent.
  @POST('/api/v1/users/{userId}/activate')
  Future<UserResponse> usersActivate({@Path('userId') required String userId});

  /// Désactiver : plus de connexion ni de synchronisation, l'historique reste. 422 `DERNIER_ADMINISTRATEUR`.
  @POST('/api/v1/users/{userId}/deactivate')
  Future<UserResponse> usersDeactivate({
    @Path('userId') required String userId,
  });

  /// Générer un nouveau mot de passe provisoire : l'ancien ne marche plus et les sessions tombent.
  @POST('/api/v1/users/{userId}/reset-password')
  Future<UserCredentialsResponse> usersResetPassword({
    @Path('userId') required String userId,
  });
}
