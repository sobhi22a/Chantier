// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_sub_status_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateSubStatusRequest _$CreateSubStatusRequestFromJson(
  Map<String, dynamic> json,
) => _CreateSubStatusRequest(
  parentStatus: json['parentStatus'] == null
      ? null
      : RequestStatus.fromJson(json['parentStatus'] as String),
  nameFr: json['nameFr'] as String,
  color: json['color'] as String,
  nameAr: json['nameAr'] as String?,
  sortOrder: (json['sortOrder'] as num?)?.toInt(),
);

Map<String, dynamic> _$CreateSubStatusRequestToJson(
  _CreateSubStatusRequest instance,
) => <String, dynamic>{
  'parentStatus': instance.parentStatus,
  'nameFr': instance.nameFr,
  'color': instance.color,
  'nameAr': instance.nameAr,
  'sortOrder': instance.sortOrder,
};
