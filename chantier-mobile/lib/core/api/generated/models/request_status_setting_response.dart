// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_status.dart';

part 'request_status_setting_response.freezed.dart';
part 'request_status_setting_response.g.dart';

/// Libelle et couleur d'un statut systeme ; une valeur absente = valeur d'origine de l'application.
@Freezed()
abstract class RequestStatusSettingResponse
    with _$RequestStatusSettingResponse {
  const factory RequestStatusSettingResponse({
    required RequestStatus status,
    String? labelFr,
    String? labelAr,
    String? color,
  }) = _RequestStatusSettingResponse;

  factory RequestStatusSettingResponse.fromJson(Map<String, Object?> json) =>
      _$RequestStatusSettingResponseFromJson(json);
}
