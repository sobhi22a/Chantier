// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'product_unit_price.freezed.dart';
part 'product_unit_price.g.dart';

/// Prix d'une unite d'un produit, en DZD hors taxes (donnee commerciale, ADR 0012).
@Freezed()
abstract class ProductUnitPrice with _$ProductUnitPrice {
  const factory ProductUnitPrice({
    required MeasureUnit unit,
    required double price,
  }) = _ProductUnitPrice;

  factory ProductUnitPrice.fromJson(Map<String, Object?> json) =>
      _$ProductUnitPriceFromJson(json);
}
