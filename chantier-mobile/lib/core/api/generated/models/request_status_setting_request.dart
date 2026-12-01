// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'request_status_setting_request.freezed.dart';
part 'request_status_setting_request.g.dart';

/// Libellé et couleur d'un statut système ; une valeur vide revient à l'origine.
@Freezed()
abstract class RequestStatusSettingRequest with _$RequestStatusSettingRequest {
  const factory RequestStatusSettingRequest({
    String? labelFr,
    String? labelAr,

    /// `gray blue cyan teal green yellow orange red grape violet`.
    String? color,
  }) = _RequestStatusSettingRequest;

  factory RequestStatusSettingRequest.fromJson(Map<String, Object?> json) =>
      _$RequestStatusSettingRequestFromJson(json);
}
