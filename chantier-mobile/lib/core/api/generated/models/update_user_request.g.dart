// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_user_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateUserRequest _$UpdateUserRequestFromJson(Map<String, dynamic> json) =>
    _UpdateUserRequest(
      version: json['version'] as String,
      fullName: json['fullName'] as String,
      roleName: json['roleName'] as String,
      language: json['language'] as String,
      phone: json['phone'] as String?,
    );

Map<String, dynamic> _$UpdateUserRequestToJson(_UpdateUserRequest instance) =>
    <String, dynamic>{
      'version': instance.version,
      'fullName': instance.fullName,
      'roleName': instance.roleName,
      'language': instance.language,
      'phone': instance.phone,
    };
