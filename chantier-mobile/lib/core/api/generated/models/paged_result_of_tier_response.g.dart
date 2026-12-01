// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_result_of_tier_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PagedResultOfTierResponse _$PagedResultOfTierResponseFromJson(
  Map<String, dynamic> json,
) => _PagedResultOfTierResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => TierResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalCount: (json['totalCount'] as num).toInt(),
);

Map<String, dynamic> _$PagedResultOfTierResponseToJson(
  _PagedResultOfTierResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalCount': instance.totalCount,
};
