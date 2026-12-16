// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_unit_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateUnitRequest _$UpdateUnitRequestFromJson(Map<String, dynamic> json) =>
    _UpdateUnitRequest(
      version: json['version'] as String,
      nameFr: json['nameFr'] as String,
      symbolFr: json['symbolFr'] as String,
      nameAr: json['nameAr'] as String?,
      symbolAr: json['symbolAr'] as String?,
    );

Map<String, dynamic> _$UpdateUnitRequestToJson(_UpdateUnitRequest instance) =>
    <String, dynamic>{
      'version': instance.version,
      'nameFr': instance.nameFr,
      'symbolFr': instance.symbolFr,
      'nameAr': instance.nameAr,
      'symbolAr': instance.symbolAr,
    };
