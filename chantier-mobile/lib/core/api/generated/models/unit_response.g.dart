// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UnitResponse _$UnitResponseFromJson(Map<String, dynamic> json) =>
    _UnitResponse(
      id: json['id'] as String,
      code: json['code'] as String,
      nameFr: json['nameFr'] as String,
      nameAr: json['nameAr'] as String?,
      symbolFr: json['symbolFr'] as String,
      symbolAr: json['symbolAr'] as String?,
      isActive: json['isActive'] as bool,
      version: json['version'] as String,
    );

Map<String, dynamic> _$UnitResponseToJson(_UnitResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'nameFr': instance.nameFr,
      'nameAr': instance.nameAr,
      'symbolFr': instance.symbolFr,
      'symbolAr': instance.symbolAr,
      'isActive': instance.isActive,
      'version': instance.version,
    };
