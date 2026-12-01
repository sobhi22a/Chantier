// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoleResponse _$RoleResponseFromJson(Map<String, dynamic> json) =>
    _RoleResponse(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      isSystem: json['isSystem'] as bool,
      isLocked: json['isLocked'] as bool,
      userCount: (json['userCount'] as num).toInt(),
      permissions: (json['permissions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      version: json['version'] as String,
    );

Map<String, dynamic> _$RoleResponseToJson(_RoleResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'isSystem': instance.isSystem,
      'isLocked': instance.isLocked,
      'userCount': instance.userCount,
      'permissions': instance.permissions,
      'version': instance.version,
    };
