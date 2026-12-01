// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_user_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateUserRequest _$CreateUserRequestFromJson(Map<String, dynamic> json) =>
    _CreateUserRequest(
      userName: json['userName'] as String,
      fullName: json['fullName'] as String,
      roleName: json['roleName'] as String,
      language: json['language'] as String,
      phone: json['phone'] as String?,
    );

Map<String, dynamic> _$CreateUserRequestToJson(_CreateUserRequest instance) =>
    <String, dynamic>{
      'userName': instance.userName,
      'fullName': instance.fullName,
      'roleName': instance.roleName,
      'language': instance.language,
      'phone': instance.phone,
    };
