// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_status.dart';

part 'request_sub_status_response.freezed.dart';
part 'request_sub_status_response.g.dart';

@Freezed()
abstract class RequestSubStatusResponse with _$RequestSubStatusResponse {
  const factory RequestSubStatusResponse({
    required String id,
    required RequestStatus parentStatus,
    required String nameFr,
    required String color,
    required int sortOrder,
    required bool isActive,
    required String version,
    String? nameAr,
  }) = _RequestSubStatusResponse;

  factory RequestSubStatusResponse.fromJson(Map<String, Object?> json) =>
      _$RequestSubStatusResponseFromJson(json);
}
