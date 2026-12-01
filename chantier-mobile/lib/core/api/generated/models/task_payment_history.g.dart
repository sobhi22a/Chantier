// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_payment_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskPaymentHistory _$TaskPaymentHistoryFromJson(Map<String, dynamic> json) =>
    _TaskPaymentHistory(
      payslipId: json['payslipId'] as String,
      month: json['month'] as String,
      progress: (json['progress'] as num).toInt(),
      percent: (json['percent'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
      paidOn: json['paidOn'] == null
          ? null
          : DateTime.parse(json['paidOn'] as String),
      paidByName: json['paidByName'] as String?,
    );

Map<String, dynamic> _$TaskPaymentHistoryToJson(_TaskPaymentHistory instance) =>
    <String, dynamic>{
      'payslipId': instance.payslipId,
      'month': instance.month,
      'progress': instance.progress,
      'percent': instance.percent,
      'unitPrice': instance.unitPrice,
      'amount': instance.amount,
      'paidOn': instance.paidOn?.toIso8601String(),
      'paidByName': instance.paidByName,
    };
