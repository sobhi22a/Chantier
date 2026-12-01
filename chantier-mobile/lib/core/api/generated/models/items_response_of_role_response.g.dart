// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_role_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfRoleResponse _$ItemsResponseOfRoleResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfRoleResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => RoleResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfRoleResponseToJson(
  _ItemsResponseOfRoleResponse instance,
) => <String, dynamic>{'items': instance.items};
