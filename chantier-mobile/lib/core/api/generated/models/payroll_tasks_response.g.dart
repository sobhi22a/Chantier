// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_tasks_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollTasksResponse _$PayrollTasksResponseFromJson(
  Map<String, dynamic> json,
) => _PayrollTasksResponse(
  tierId: json['tierId'] as String,
  month: json['month'] as String,
  slipVersion: json['slipVersion'] as String?,
  slipIsPaid: json['slipIsPaid'] as bool,
  items: (json['items'] as List<dynamic>)
      .map((e) => PayrollTaskResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PayrollTasksResponseToJson(
  _PayrollTasksResponse instance,
) => <String, dynamic>{
  'tierId': instance.tierId,
  'month': instance.month,
  'slipVersion': instance.slipVersion,
  'slipIsPaid': instance.slipIsPaid,
  'items': instance.items,
};
