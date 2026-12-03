// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duplicate_zone_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DuplicateZoneRequest _$DuplicateZoneRequestFromJson(
  Map<String, dynamic> json,
) => _DuplicateZoneRequest(
  clientId: json['clientId'] as String?,
  block: json['block'] as String?,
  count: (json['count'] as num?)?.toInt(),
  elevation: (json['elevation'] as num?)?.toDouble(),
);

Map<String, dynamic> _$DuplicateZoneRequestToJson(
  _DuplicateZoneRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'block': instance.block,
  'count': instance.count,
  'elevation': instance.elevation,
};
