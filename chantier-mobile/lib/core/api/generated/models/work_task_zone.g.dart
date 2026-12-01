// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_task_zone.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkTaskZone _$WorkTaskZoneFromJson(Map<String, dynamic> json) =>
    _WorkTaskZone(
      zoneId: json['zoneId'] as String,
      block: json['block'] as String,
      elevation: (json['elevation'] as num?)?.toDouble(),
      roomType: json['roomType'] as String?,
      roomNumber: (json['roomNumber'] as num?)?.toInt(),
      roomLabel: json['roomLabel'] as String?,
      area: (json['area'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$WorkTaskZoneToJson(_WorkTaskZone instance) =>
    <String, dynamic>{
      'zoneId': instance.zoneId,
      'block': instance.block,
      'elevation': instance.elevation,
      'roomType': instance.roomType,
      'roomNumber': instance.roomNumber,
      'roomLabel': instance.roomLabel,
      'area': instance.area,
    };
