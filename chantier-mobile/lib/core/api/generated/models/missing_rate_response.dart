// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'missing_rate_response.freezed.dart';
part 'missing_rate_response.g.dart';

/// Métier et unité d'un travail à payer qui n'a pas encore de prix.
@Freezed()
abstract class MissingRateResponse with _$MissingRateResponse {
  const factory MissingRateResponse({
    required String tradeId,
    required String tradeNameFr,
    required String? tradeNameAr,
    required MeasureUnit unit,
  }) = _MissingRateResponse;

  factory MissingRateResponse.fromJson(Map<String, Object?> json) =>
      _$MissingRateResponseFromJson(json);
}
