// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_user_request.freezed.dart';
part 'update_user_request.g.dart';

/// Modification d'un compte ; l'identifiant de connexion ne change pas.
@Freezed()
abstract class UpdateUserRequest with _$UpdateUserRequest {
  const factory UpdateUserRequest({
    /// Version lue avec le compte ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Nom complet affiché.
    required String fullName,

    /// Nom du rôle.
    required String roleName,

    /// `fr` ou `ar`.
    required String language,

    /// Téléphone ; ignoré sans la permission `UserPhone.View`.
    String? phone,
  }) = _UpdateUserRequest;

  factory UpdateUserRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateUserRequestFromJson(json);
}
