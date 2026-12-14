// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone_level_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ZoneLevelRequest _$ZoneLevelRequestFromJson(Map<String, dynamic> json) =>
    _ZoneLevelRequest(
      roomType: json['roomType'] as String,
      count: (json['count'] as num?)?.toInt(),
      startNumber: (json['startNumber'] as num?)?.toInt(),
      area: (json['area'] as num?)?.toDouble(),
      elevationStart: (json['elevationStart'] as num?)?.toDouble(),
      elevationStep: (json['elevationStep'] as num?)?.toDouble(),
      sameLevelAsPrevious: json['sameLevelAsPrevious'] as bool?,
    );

Map<String, dynamic> _$ZoneLevelRequestToJson(_ZoneLevelRequest instance) =>
    <String, dynamic>{
      'roomType': instance.roomType,
      'count': instance.count,
      'startNumber': instance.startNumber,
      'area': instance.area,
      'elevationStart': instance.elevationStart,
      'elevationStep': instance.elevationStep,
      'sameLevelAsPrevious': instance.sameLevelAsPrevious,
    };
