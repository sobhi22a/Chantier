// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_unit_rate_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateUnitRateRequest _$CreateUnitRateRequestFromJson(
  Map<String, dynamic> json,
) => _CreateUnitRateRequest(
  unit: json['unit'] == null
      ? null
      : MeasureUnit.fromJson(json['unit'] as String),
  unitPrice: (json['unitPrice'] as num).toDouble(),
);

Map<String, dynamic> _$CreateUnitRateRequestToJson(
  _CreateUnitRateRequest instance,
) => <String, dynamic>{'unit': instance.unit, 'unitPrice': instance.unitPrice};
