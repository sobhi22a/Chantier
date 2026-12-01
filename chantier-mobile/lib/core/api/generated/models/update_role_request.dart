// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_role_request.freezed.dart';
part 'update_role_request.g.dart';

/// Modification d'un rôle : description et liste complète des permissions.
@Freezed()
abstract class UpdateRoleRequest with _$UpdateRoleRequest {
  const factory UpdateRoleRequest({
    /// Version lue avec le rôle ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Liste complète des permissions du rôle.
    required List<String> permissions,

    /// Description facultative.
    String? description,
  }) = _UpdateRoleRequest;

  factory UpdateRoleRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateRoleRequestFromJson(json);
}
