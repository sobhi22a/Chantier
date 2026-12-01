// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_rate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UnitRateResponse _$UnitRateResponseFromJson(Map<String, dynamic> json) =>
    _UnitRateResponse(
      id: json['id'] as String,
      unit: MeasureUnit.fromJson(json['unit'] as String),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      version: json['version'] as String,
    );

Map<String, dynamic> _$UnitRateResponseToJson(_UnitRateResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'unit': instance.unit,
      'unitPrice': instance.unitPrice,
      'version': instance.version,
    };
