// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_credentials_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserCredentialsResponse _$UserCredentialsResponseFromJson(
  Map<String, dynamic> json,
) => _UserCredentialsResponse(
  user: UserResponse.fromJson(json['user'] as Map<String, dynamic>),
  temporaryPassword: json['temporaryPassword'] as String,
);

Map<String, dynamic> _$UserCredentialsResponseToJson(
  _UserCredentialsResponse instance,
) => <String, dynamic>{
  'user': instance.user,
  'temporaryPassword': instance.temporaryPassword,
};
