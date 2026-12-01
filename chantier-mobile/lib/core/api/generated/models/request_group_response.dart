// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'material_request_response.dart';

part 'request_group_response.freezed.dart';
part 'request_group_response.g.dart';

/// Demande creee avec ses lignes.
@Freezed()
abstract class RequestGroupResponse with _$RequestGroupResponse {
  const factory RequestGroupResponse({
    required String id,
    required String number,
    required List<MaterialRequestResponse> lines,
    String? note,
  }) = _RequestGroupResponse;

  factory RequestGroupResponse.fromJson(Map<String, Object?> json) =>
      _$RequestGroupResponseFromJson(json);
}
