// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permission_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PermissionResponse _$PermissionResponseFromJson(Map<String, dynamic> json) =>
    _PermissionResponse(
      code: json['code'] as String,
      resource: json['resource'] as String,
      action: json['action'] as String,
      reservedToAdmin: json['reservedToAdmin'] as bool,
      reservedToDirection: json['reservedToDirection'] as bool,
    );

Map<String, dynamic> _$PermissionResponseToJson(_PermissionResponse instance) =>
    <String, dynamic>{
      'code': instance.code,
      'resource': instance.resource,
      'action': instance.action,
      'reservedToAdmin': instance.reservedToAdmin,
      'reservedToDirection': instance.reservedToDirection,
    };
