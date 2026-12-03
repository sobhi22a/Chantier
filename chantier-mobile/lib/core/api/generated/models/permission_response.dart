// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'permission_response.freezed.dart';
part 'permission_response.g.dart';

/// Permission connue de l'application.
@Freezed()
abstract class PermissionResponse with _$PermissionResponse {
  const factory PermissionResponse({
    required String code,
    required String resource,
    required String action,

    /// Réservée au rôle Admin : ne peut être donnée à aucun autre.
    required bool reservedToAdmin,

    /// Réservée au rôle Direction (et Admin) : ne peut être donnée à aucun autre rôle.
    required bool reservedToDirection,
  }) = _PermissionResponse;

  factory PermissionResponse.fromJson(Map<String, Object?> json) =>
      _$PermissionResponseFromJson(json);
}
