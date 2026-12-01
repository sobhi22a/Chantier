// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'role_response.freezed.dart';
part 'role_response.g.dart';

/// Rôle et ses permissions.
@Freezed()
abstract class RoleResponse with _$RoleResponse {
  const factory RoleResponse({
    required String id,
    required String name,
    required String? description,

    /// Rôle fixe fourni par l'application.
    required bool isSystem,

    /// Droits non modifiables (administrateur).
    required bool isLocked,

    /// Nombre de comptes qui ont ce rôle.
    required int userCount,
    required List<String> permissions,
    required String version,
  }) = _RoleResponse;

  factory RoleResponse.fromJson(Map<String, Object?> json) =>
      _$RoleResponseFromJson(json);
}
