// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_work_task_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfWorkTaskResponse _$ItemsResponseOfWorkTaskResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfWorkTaskResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => WorkTaskResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfWorkTaskResponseToJson(
  _ItemsResponseOfWorkTaskResponse instance,
) => <String, dynamic>{'items': instance.items};
