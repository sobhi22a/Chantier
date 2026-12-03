// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_prices.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UnitPrices _$UnitPricesFromJson(Map<String, dynamic> json) => _UnitPrices(
  unit: Unit.fromJson(json['unit'] as String),
  price: (json['price'] as num).toDouble(),
);

Map<String, dynamic> _$UnitPricesToJson(_UnitPrices instance) =>
    <String, dynamic>{'unit': instance.unit, 'price': instance.price};
