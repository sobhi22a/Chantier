// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_payment_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskPaymentBody _$TaskPaymentBodyFromJson(Map<String, dynamic> json) =>
    _TaskPaymentBody(
      taskId: json['taskId'] as String,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      percent: (json['percent'] as num).toInt(),
      progress: (json['progress'] as num?)?.toInt(),
    );

Map<String, dynamic> _$TaskPaymentBodyToJson(_TaskPaymentBody instance) =>
    <String, dynamic>{
      'taskId': instance.taskId,
      'unitPrice': instance.unitPrice,
      'percent': instance.percent,
      'progress': instance.progress,
    };
