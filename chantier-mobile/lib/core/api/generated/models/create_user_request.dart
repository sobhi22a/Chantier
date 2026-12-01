// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_user_request.freezed.dart';
part 'create_user_request.g.dart';

/// Création d'un compte. Aucun mot de passe : le serveur en génère un provisoire.
@Freezed()
abstract class CreateUserRequest with _$CreateUserRequest {
  const factory CreateUserRequest({
    /// Identifiant de connexion (unique, 3 à 64 caractères sans accent).
    required String userName,

    /// Nom complet affiché.
    required String fullName,

    /// Nom du rôle ; aucune valeur par défaut.
    required String roleName,

    /// `fr` ou `ar`.
    required String language,

    /// Téléphone au format algérien (facultatif).
    String? phone,
  }) = _CreateUserRequest;

  factory CreateUserRequest.fromJson(Map<String, Object?> json) =>
      _$CreateUserRequestFromJson(json);
}
