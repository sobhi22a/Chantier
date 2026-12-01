// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_rate_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayRateBody _$PayRateBodyFromJson(Map<String, dynamic> json) => _PayRateBody(
  tradeId: json['tradeId'] as String,
  unit: json['unit'] == null
      ? null
      : MeasureUnit.fromJson(json['unit'] as String),
  unitPrice: (json['unitPrice'] as num).toDouble(),
);

Map<String, dynamic> _$PayRateBodyToJson(_PayRateBody instance) =>
    <String, dynamic>{
      'tradeId': instance.tradeId,
      'unit': instance.unit,
      'unitPrice': instance.unitPrice,
    };
