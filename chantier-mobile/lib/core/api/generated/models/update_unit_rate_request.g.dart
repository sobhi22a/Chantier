// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_unit_rate_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateUnitRateRequest _$UpdateUnitRateRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateUnitRateRequest(
  version: json['version'] as String,
  unitPrice: (json['unitPrice'] as num).toDouble(),
);

Map<String, dynamic> _$UpdateUnitRateRequestToJson(
  _UpdateUnitRateRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'unitPrice': instance.unitPrice,
};
