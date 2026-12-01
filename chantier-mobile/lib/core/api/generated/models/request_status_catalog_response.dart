// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_status_setting_response.dart';
import 'request_sub_status_response.dart';

part 'request_status_catalog_response.freezed.dart';
part 'request_status_catalog_response.g.dart';

/// Les statuts systeme personnalises (seuls ceux qui le sont) et les sous-statuts.
@Freezed()
abstract class RequestStatusCatalogResponse
    with _$RequestStatusCatalogResponse {
  const factory RequestStatusCatalogResponse({
    required List<RequestStatusSettingResponse> statuses,
    required List<RequestSubStatusResponse> subStatuses,
  }) = _RequestStatusCatalogResponse;

  factory RequestStatusCatalogResponse.fromJson(Map<String, Object?> json) =>
      _$RequestStatusCatalogResponseFromJson(json);
}
