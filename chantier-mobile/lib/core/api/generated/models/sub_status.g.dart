// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sub_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SubStatus _$SubStatusFromJson(Map<String, dynamic> json) => _SubStatus(
  id: json['id'] as String,
  nameFr: json['nameFr'] as String,
  nameAr: json['nameAr'] as String?,
  color: json['color'] as String,
);

Map<String, dynamic> _$SubStatusToJson(_SubStatus instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nameFr': instance.nameFr,
      'nameAr': instance.nameAr,
      'color': instance.color,
    };
