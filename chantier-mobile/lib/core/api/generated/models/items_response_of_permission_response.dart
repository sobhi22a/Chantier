// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'permission_response.dart';

part 'items_response_of_permission_response.freezed.dart';
part 'items_response_of_permission_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfPermissionResponse
    with _$ItemsResponseOfPermissionResponse {
  const factory ItemsResponseOfPermissionResponse({
    required List<PermissionResponse> items,
  }) = _ItemsResponseOfPermissionResponse;

  factory ItemsResponseOfPermissionResponse.fromJson(
    Map<String, Object?> json,
  ) => _$ItemsResponseOfPermissionResponseFromJson(json);
}
