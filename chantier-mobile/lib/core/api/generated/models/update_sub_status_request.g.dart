// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_sub_status_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateSubStatusRequest _$UpdateSubStatusRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateSubStatusRequest(
  version: json['version'] as String,
  nameFr: json['nameFr'] as String,
  color: json['color'] as String,
  nameAr: json['nameAr'] as String?,
  sortOrder: (json['sortOrder'] as num?)?.toInt(),
);

Map<String, dynamic> _$UpdateSubStatusRequestToJson(
  _UpdateSubStatusRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'nameFr': instance.nameFr,
  'color': instance.color,
  'nameAr': instance.nameAr,
  'sortOrder': instance.sortOrder,
};
