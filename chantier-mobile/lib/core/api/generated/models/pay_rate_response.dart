// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'pay_rate_response.freezed.dart';
part 'pay_rate_response.g.dart';

/// Prix unitaire d'un métier, en DZD.
@Freezed()
abstract class PayRateResponse with _$PayRateResponse {
  const factory PayRateResponse({
    required String tradeId,
    required String tradeNameFr,
    required String? tradeNameAr,
    required MeasureUnit unit,
    required double unitPrice,
  }) = _PayRateResponse;

  factory PayRateResponse.fromJson(Map<String, Object?> json) =>
      _$PayRateResponseFromJson(json);
}
