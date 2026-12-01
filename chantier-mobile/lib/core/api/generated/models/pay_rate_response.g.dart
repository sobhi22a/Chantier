// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_rate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayRateResponse _$PayRateResponseFromJson(Map<String, dynamic> json) =>
    _PayRateResponse(
      tradeId: json['tradeId'] as String,
      tradeNameFr: json['tradeNameFr'] as String,
      tradeNameAr: json['tradeNameAr'] as String?,
      unit: MeasureUnit.fromJson(json['unit'] as String),
      unitPrice: (json['unitPrice'] as num).toDouble(),
    );

Map<String, dynamic> _$PayRateResponseToJson(_PayRateResponse instance) =>
    <String, dynamic>{
      'tradeId': instance.tradeId,
      'tradeNameFr': instance.tradeNameFr,
      'tradeNameAr': instance.tradeNameAr,
      'unit': instance.unit,
      'unitPrice': instance.unitPrice,
    };
