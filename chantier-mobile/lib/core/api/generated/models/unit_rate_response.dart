// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'unit_rate_response.freezed.dart';
part 'unit_rate_response.g.dart';

/// Prix par défaut d'une unité, en DZD.
@Freezed()
abstract class UnitRateResponse with _$UnitRateResponse {
  const factory UnitRateResponse({
    required String id,
    required MeasureUnit unit,
    required double unitPrice,
    required String version,
  }) = _UnitRateResponse;

  factory UnitRateResponse.fromJson(Map<String, Object?> json) =>
      _$UnitRateResponseFromJson(json);
}
