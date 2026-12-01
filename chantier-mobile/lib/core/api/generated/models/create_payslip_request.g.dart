// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_payslip_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreatePayslipRequest _$CreatePayslipRequestFromJson(
  Map<String, dynamic> json,
) => _CreatePayslipRequest(
  tierId: json['tierId'] as String,
  month: json['month'] as String,
  absenceDays: (json['absenceDays'] as num?)?.toDouble(),
  bonus: (json['bonus'] as num?)?.toDouble(),
  deduction: (json['deduction'] as num?)?.toDouble(),
  note: json['note'] as String?,
);

Map<String, dynamic> _$CreatePayslipRequestToJson(
  _CreatePayslipRequest instance,
) => <String, dynamic>{
  'tierId': instance.tierId,
  'month': instance.month,
  'absenceDays': instance.absenceDays,
  'bonus': instance.bonus,
  'deduction': instance.deduction,
  'note': instance.note,
};
