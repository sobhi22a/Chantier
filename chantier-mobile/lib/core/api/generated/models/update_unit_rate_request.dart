// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_unit_rate_request.freezed.dart';
part 'update_unit_rate_request.g.dart';

/// Changer le prix par défaut d'une unité.
@Freezed()
abstract class UpdateUnitRateRequest with _$UpdateUnitRateRequest {
  const factory UpdateUnitRateRequest({
    /// Version lue avec le prix ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Prix d'une unité en DZD, supérieur à 0.
    required double unitPrice,
  }) = _UpdateUnitRateRequest;

  factory UpdateUnitRateRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateUnitRateRequestFromJson(json);
}
