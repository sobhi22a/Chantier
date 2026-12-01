// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_role_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateRoleRequest _$CreateRoleRequestFromJson(Map<String, dynamic> json) =>
    _CreateRoleRequest(
      name: json['name'] as String,
      permissions: (json['permissions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$CreateRoleRequestToJson(_CreateRoleRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'permissions': instance.permissions,
      'description': instance.description,
    };
