// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_payslip_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdatePayslipRequest _$UpdatePayslipRequestFromJson(
  Map<String, dynamic> json,
) => _UpdatePayslipRequest(
  version: json['version'] as String,
  absenceDays: (json['absenceDays'] as num?)?.toDouble(),
  bonus: (json['bonus'] as num?)?.toDouble(),
  deduction: (json['deduction'] as num?)?.toDouble(),
  note: json['note'] as String?,
);

Map<String, dynamic> _$UpdatePayslipRequestToJson(
  _UpdatePayslipRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'absenceDays': instance.absenceDays,
  'bonus': instance.bonus,
  'deduction': instance.deduction,
  'note': instance.note,
};
