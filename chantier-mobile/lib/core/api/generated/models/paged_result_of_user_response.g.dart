// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_result_of_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PagedResultOfUserResponse _$PagedResultOfUserResponseFromJson(
  Map<String, dynamic> json,
) => _PagedResultOfUserResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => UserResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalCount: (json['totalCount'] as num).toInt(),
);

Map<String, dynamic> _$PagedResultOfUserResponseToJson(
  _PagedResultOfUserResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalCount': instance.totalCount,
};
