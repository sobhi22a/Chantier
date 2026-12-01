// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_work_tasks_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateWorkTasksRequest _$CreateWorkTasksRequestFromJson(
  Map<String, dynamic> json,
) => _CreateWorkTasksRequest(
  tierId: json['tierId'] as String,
  tradeId: json['tradeId'] as String,
  unit: json['unit'] == null
      ? null
      : MeasureUnit.fromJson(json['unit'] as String),
  plannedDate: json['plannedDate'] == null
      ? null
      : DateTime.parse(json['plannedDate'] as String),
  lines: (json['lines'] as List<dynamic>)
      .map((e) => WorkTaskLineBody.fromJson(e as Map<String, dynamic>))
      .toList(),
  completedOn: json['completedOn'] == null
      ? null
      : DateTime.parse(json['completedOn'] as String),
  note: json['note'] as String?,
);

Map<String, dynamic> _$CreateWorkTasksRequestToJson(
  _CreateWorkTasksRequest instance,
) => <String, dynamic>{
  'tierId': instance.tierId,
  'tradeId': instance.tradeId,
  'unit': instance.unit,
  'plannedDate': instance.plannedDate?.toIso8601String(),
  'lines': instance.lines,
  'completedOn': instance.completedOn?.toIso8601String(),
  'note': instance.note,
};
