// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'create_unit_rate_request.freezed.dart';
part 'create_unit_rate_request.g.dart';

/// Prix par défaut d'une unité.
@Freezed()
abstract class CreateUnitRateRequest with _$CreateUnitRateRequest {
  const factory CreateUnitRateRequest({
    /// Unité.
    required MeasureUnit? unit,

    /// Prix d'une unité en DZD, supérieur à 0.
    required double unitPrice,
  }) = _CreateUnitRateRequest;

  factory CreateUnitRateRequest.fromJson(Map<String, Object?> json) =>
      _$CreateUnitRateRequestFromJson(json);
}
