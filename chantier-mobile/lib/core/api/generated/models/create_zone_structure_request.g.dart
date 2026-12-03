// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_zone_structure_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateZoneStructureRequest _$CreateZoneStructureRequestFromJson(
  Map<String, dynamic> json,
) => _CreateZoneStructureRequest(
  levels: (json['levels'] as List<dynamic>)
      .map((e) => ZoneLevelRequest.fromJson(e as Map<String, dynamic>))
      .toList(),
  clientId: json['clientId'] as String?,
  parentId: json['parentId'] as String?,
  block: json['block'] as String?,
);

Map<String, dynamic> _$CreateZoneStructureRequestToJson(
  _CreateZoneStructureRequest instance,
) => <String, dynamic>{
  'levels': instance.levels,
  'clientId': instance.clientId,
  'parentId': instance.parentId,
  'block': instance.block,
};
