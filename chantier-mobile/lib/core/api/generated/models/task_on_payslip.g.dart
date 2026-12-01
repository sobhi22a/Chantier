// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_on_payslip.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskOnPayslip _$TaskOnPayslipFromJson(Map<String, dynamic> json) =>
    _TaskOnPayslip(
      percent: (json['percent'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
    );

Map<String, dynamic> _$TaskOnPayslipToJson(_TaskOnPayslip instance) =>
    <String, dynamic>{
      'percent': instance.percent,
      'unitPrice': instance.unitPrice,
      'amount': instance.amount,
    };
