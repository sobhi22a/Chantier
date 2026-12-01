// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_role_request.freezed.dart';
part 'create_role_request.g.dart';

/// Création d'un rôle.
@Freezed()
abstract class CreateRoleRequest with _$CreateRoleRequest {
  const factory CreateRoleRequest({
    /// Nom unique ; il ne pourra plus être changé.
    required String name,

    /// Permissions `Ressource.Action` données au rôle.
    required List<String> permissions,

    /// Description facultative.
    String? description,
  }) = _CreateRoleRequest;

  factory CreateRoleRequest.fromJson(Map<String, Object?> json) =>
      _$CreateRoleRequestFromJson(json);
}
