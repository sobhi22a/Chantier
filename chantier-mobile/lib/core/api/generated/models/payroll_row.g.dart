// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollRow _$PayrollRowFromJson(Map<String, dynamic> json) => _PayrollRow(
  tierId: json['tierId'] as String,
  kind: PayrollPersonKind.fromJson(json['kind'] as String),
  fullName: json['fullName'] as String,
  isActive: json['isActive'] as bool,
  mode: json['mode'] == null ? null : PayMode.fromJson(json['mode'] as String),
  monthlySalary: (json['monthlySalary'] as num?)?.toDouble(),
  pendingTaskCount: (json['pendingTaskCount'] as num).toInt(),
  pendingAmount: (json['pendingAmount'] as num).toDouble(),
  missingRateCount: (json['missingRateCount'] as num).toInt(),
  cashAdvanceAmount: (json['cashAdvanceAmount'] as num).toDouble(),
  attendanceAbsenceDays: (json['attendanceAbsenceDays'] as num).toDouble(),
  payslip: json['payslip'] == null
      ? null
      : PayslipResponse.fromJson(json['payslip'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PayrollRowToJson(_PayrollRow instance) =>
    <String, dynamic>{
      'tierId': instance.tierId,
      'kind': instance.kind,
      'fullName': instance.fullName,
      'isActive': instance.isActive,
      'mode': instance.mode,
      'monthlySalary': instance.monthlySalary,
      'pendingTaskCount': instance.pendingTaskCount,
      'pendingAmount': instance.pendingAmount,
      'missingRateCount': instance.missingRateCount,
      'cashAdvanceAmount': instance.cashAdvanceAmount,
      'attendanceAbsenceDays': instance.attendanceAbsenceDays,
      'payslip': instance.payslip,
    };
