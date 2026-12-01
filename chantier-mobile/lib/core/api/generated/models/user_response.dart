// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_response.freezed.dart';
part 'user_response.g.dart';

/// Compte vu par l'administration. `phone` est <b>absent</b> (clé non écrite) sans la permission `UserPhone.View` (H-17).
@Freezed()
abstract class UserResponse with _$UserResponse {
  const factory UserResponse({
    required String id,
    required String userName,
    required String fullName,
    required String role,
    required String language,
    required bool isActive,
    required DateTime? deactivatedAt,
    required bool mustChangePassword,
    required String version,
    required DateTime? createdAt,
    required String? createdByName,
    required DateTime? updatedAt,
    required String? updatedByName,

    /// Téléphone du compte ; donnée personnelle.
    String? phone,
  }) = _UserResponse;

  factory UserResponse.fromJson(Map<String, Object?> json) =>
      _$UserResponseFromJson(json);
}
