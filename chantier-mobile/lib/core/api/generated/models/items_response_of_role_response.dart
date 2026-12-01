// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'role_response.dart';

part 'items_response_of_role_response.freezed.dart';
part 'items_response_of_role_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfRoleResponse with _$ItemsResponseOfRoleResponse {
  const factory ItemsResponseOfRoleResponse({
    required List<RoleResponse> items,
  }) = _ItemsResponseOfRoleResponse;

  factory ItemsResponseOfRoleResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfRoleResponseFromJson(json);
}
