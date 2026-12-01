// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_work_task_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateWorkTaskRequest _$UpdateWorkTaskRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateWorkTaskRequest(
  version: json['version'] as String,
  zoneId: json['zoneId'] as String,
  tierId: json['tierId'] as String,
  tradeId: json['tradeId'] as String,
  quantity: (json['quantity'] as num).toDouble(),
  unit: json['unit'] == null
      ? null
      : MeasureUnit.fromJson(json['unit'] as String),
  plannedDate: json['plannedDate'] == null
      ? null
      : DateTime.parse(json['plannedDate'] as String),
  completedOn: json['completedOn'] == null
      ? null
      : DateTime.parse(json['completedOn'] as String),
  note: json['note'] as String?,
);

Map<String, dynamic> _$UpdateWorkTaskRequestToJson(
  _UpdateWorkTaskRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'zoneId': instance.zoneId,
  'tierId': instance.tierId,
  'tradeId': instance.tradeId,
  'quantity': instance.quantity,
  'unit': instance.unit,
  'plannedDate': instance.plannedDate?.toIso8601String(),
  'completedOn': instance.completedOn?.toIso8601String(),
  'note': instance.note,
};
