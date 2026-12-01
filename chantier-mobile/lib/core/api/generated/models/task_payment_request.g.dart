// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_payment_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskPaymentRequest _$TaskPaymentRequestFromJson(Map<String, dynamic> json) =>
    _TaskPaymentRequest(
      month: json['month'] as String?,
      tasks: (json['tasks'] as List<dynamic>?)
          ?.map((e) => TaskPaymentBody.fromJson(e as Map<String, dynamic>))
          .toList(),
      slipVersion: json['slipVersion'] as String?,
    );

Map<String, dynamic> _$TaskPaymentRequestToJson(_TaskPaymentRequest instance) =>
    <String, dynamic>{
      'month': instance.month,
      'tasks': instance.tasks,
      'slipVersion': instance.slipVersion,
    };
