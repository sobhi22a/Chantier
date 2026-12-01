// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_result_of_work_task_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PagedResultOfWorkTaskResponse _$PagedResultOfWorkTaskResponseFromJson(
  Map<String, dynamic> json,
) => _PagedResultOfWorkTaskResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => WorkTaskResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalCount: (json['totalCount'] as num).toInt(),
);

Map<String, dynamic> _$PagedResultOfWorkTaskResponseToJson(
  _PagedResultOfWorkTaskResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalCount': instance.totalCount,
};
