// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_unit_price_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductUnitPriceRequest _$ProductUnitPriceRequestFromJson(
  Map<String, dynamic> json,
) => _ProductUnitPriceRequest(
  unit: json['unit'] == null
      ? null
      : MeasureUnit.fromJson(json['unit'] as String),
  price: (json['price'] as num).toDouble(),
);

Map<String, dynamic> _$ProductUnitPriceRequestToJson(
  _ProductUnitPriceRequest instance,
) => <String, dynamic>{'unit': instance.unit, 'price': instance.price};
