// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_role_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateRoleRequest _$UpdateRoleRequestFromJson(Map<String, dynamic> json) =>
    _UpdateRoleRequest(
      version: json['version'] as String,
      permissions: (json['permissions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$UpdateRoleRequestToJson(_UpdateRoleRequest instance) =>
    <String, dynamic>{
      'version': instance.version,
      'permissions': instance.permissions,
      'description': instance.description,
    };
