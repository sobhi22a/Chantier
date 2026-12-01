// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'pay_rate_body.freezed.dart';
part 'pay_rate_body.g.dart';

/// Prix unitaire d'un métier.
@Freezed()
abstract class PayRateBody with _$PayRateBody {
  const factory PayRateBody({
    /// Métier.
    required String tradeId,

    /// Unité payée.
    required MeasureUnit? unit,

    /// Prix d'une unité en DZD, supérieur à 0.
    required double unitPrice,
  }) = _PayRateBody;

  factory PayRateBody.fromJson(Map<String, Object?> json) =>
      _$PayRateBodyFromJson(json);
}
