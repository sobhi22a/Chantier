// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_task_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollTaskResponse _$PayrollTaskResponseFromJson(Map<String, dynamic> json) =>
    _PayrollTaskResponse(
      taskId: json['taskId'] as String,
      taskNumber: json['taskNumber'] as String,
      siteId: json['siteId'] as String,
      siteName: json['siteName'] as String,
      zone: WorkTaskZone.fromJson(json['zone'] as Map<String, dynamic>),
      tradeId: json['tradeId'] as String,
      tradeNameFr: json['tradeNameFr'] as String,
      tradeNameAr: json['tradeNameAr'] as String?,
      quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
      status: WorkTaskStatus.fromJson(json['status'] as String),
      progress: (json['progress'] as num).toInt(),
      completedOn: json['completedOn'] == null
          ? null
          : DateTime.parse(json['completedOn'] as String),
      paidPercent: (json['paidPercent'] as num).toInt(),
      isPaid: json['isPaid'] as bool,
      otherPercent: (json['otherPercent'] as num).toInt(),
      suggestedUnitPrice: (json['suggestedUnitPrice'] as num?)?.toDouble(),
      onPayslip: json['onPayslip'] == null
          ? null
          : TaskOnPayslip.fromJson(json['onPayslip'] as Map<String, dynamic>),
      history: (json['history'] as List<dynamic>)
          .map((e) => TaskPaymentHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PayrollTaskResponseToJson(
  _PayrollTaskResponse instance,
) => <String, dynamic>{
  'taskId': instance.taskId,
  'taskNumber': instance.taskNumber,
  'siteId': instance.siteId,
  'siteName': instance.siteName,
  'zone': instance.zone,
  'tradeId': instance.tradeId,
  'tradeNameFr': instance.tradeNameFr,
  'tradeNameAr': instance.tradeNameAr,
  'quantity': instance.quantity,
  'status': instance.status,
  'progress': instance.progress,
  'completedOn': instance.completedOn?.toIso8601String(),
  'paidPercent': instance.paidPercent,
  'isPaid': instance.isPaid,
  'otherPercent': instance.otherPercent,
  'suggestedUnitPrice': instance.suggestedUnitPrice,
  'onPayslip': instance.onPayslip,
  'history': instance.history,
};
