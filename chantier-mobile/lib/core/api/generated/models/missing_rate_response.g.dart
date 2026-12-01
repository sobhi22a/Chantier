// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'missing_rate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MissingRateResponse _$MissingRateResponseFromJson(Map<String, dynamic> json) =>
    _MissingRateResponse(
      tradeId: json['tradeId'] as String,
      tradeNameFr: json['tradeNameFr'] as String,
      tradeNameAr: json['tradeNameAr'] as String?,
      unit: MeasureUnit.fromJson(json['unit'] as String),
    );

Map<String, dynamic> _$MissingRateResponseToJson(
  _MissingRateResponse instance,
) => <String, dynamic>{
  'tradeId': instance.tradeId,
  'tradeNameFr': instance.tradeNameFr,
  'tradeNameAr': instance.tradeNameAr,
  'unit': instance.unit,
};
