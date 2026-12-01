// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_type_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoomTypeResponse _$RoomTypeResponseFromJson(Map<String, dynamic> json) =>
    _RoomTypeResponse(
      id: json['id'] as String,
      code: json['code'] as String,
      nameFr: json['nameFr'] as String,
      nameAr: json['nameAr'] as String?,
      isSystem: json['isSystem'] as bool,
      isActive: json['isActive'] as bool,
      version: json['version'] as String,
    );

Map<String, dynamic> _$RoomTypeResponseToJson(_RoomTypeResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'nameFr': instance.nameFr,
      'nameAr': instance.nameAr,
      'isSystem': instance.isSystem,
      'isActive': instance.isActive,
      'version': instance.version,
    };
