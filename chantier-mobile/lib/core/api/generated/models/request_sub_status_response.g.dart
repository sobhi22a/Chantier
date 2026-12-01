// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_sub_status_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestSubStatusResponse _$RequestSubStatusResponseFromJson(
  Map<String, dynamic> json,
) => _RequestSubStatusResponse(
  id: json['id'] as String,
  parentStatus: RequestStatus.fromJson(json['parentStatus'] as String),
  nameFr: json['nameFr'] as String,
  color: json['color'] as String,
  sortOrder: (json['sortOrder'] as num).toInt(),
  isActive: json['isActive'] as bool,
  version: json['version'] as String,
  nameAr: json['nameAr'] as String?,
);

Map<String, dynamic> _$RequestSubStatusResponseToJson(
  _RequestSubStatusResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'parentStatus': instance.parentStatus,
  'nameFr': instance.nameFr,
  'color': instance.color,
  'sortOrder': instance.sortOrder,
  'isActive': instance.isActive,
  'version': instance.version,
  'nameAr': instance.nameAr,
};
