// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_unit_price.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductUnitPrice _$ProductUnitPriceFromJson(Map<String, dynamic> json) =>
    _ProductUnitPrice(
      unit: MeasureUnit.fromJson(json['unit'] as String),
      price: (json['price'] as num).toDouble(),
    );

Map<String, dynamic> _$ProductUnitPriceToJson(_ProductUnitPrice instance) =>
    <String, dynamic>{'unit': instance.unit, 'price': instance.price};
