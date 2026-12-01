// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_permission_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfPermissionResponse _$ItemsResponseOfPermissionResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfPermissionResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => PermissionResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfPermissionResponseToJson(
  _ItemsResponseOfPermissionResponse instance,
) => <String, dynamic>{'items': instance.items};
