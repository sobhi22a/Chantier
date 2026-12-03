// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'product_unit_price_request.freezed.dart';
part 'product_unit_price_request.g.dart';

/// Prix d'une unité du produit.
@Freezed()
abstract class ProductUnitPriceRequest with _$ProductUnitPriceRequest {
  const factory ProductUnitPriceRequest({
    required MeasureUnit? unit,

    /// Supérieur à 0, 2 décimales au plus.
    required double price,
  }) = _ProductUnitPriceRequest;

  factory ProductUnitPriceRequest.fromJson(Map<String, Object?> json) =>
      _$ProductUnitPriceRequestFromJson(json);
}
