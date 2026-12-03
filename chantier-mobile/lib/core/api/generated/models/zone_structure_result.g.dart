// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone_structure_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ZoneStructureResult _$ZoneStructureResultFromJson(Map<String, dynamic> json) =>
    _ZoneStructureResult(
      zones: (json['zones'] as List<dynamic>)
          .map((e) => ZoneResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      created: json['created'] as bool,
    );

Map<String, dynamic> _$ZoneStructureResultToJson(
  _ZoneStructureResult instance,
) => <String, dynamic>{'zones': instance.zones, 'created': instance.created};
