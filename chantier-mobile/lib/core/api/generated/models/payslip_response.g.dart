// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payslip_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayslipResponse _$PayslipResponseFromJson(Map<String, dynamic> json) =>
    _PayslipResponse(
      id: json['id'] as String,
      tierId: json['tierId'] as String,
      fullName: json['fullName'] as String,
      month: json['month'] as String,
      mode: PayMode.fromJson(json['mode'] as String),
      baseSalary: (json['baseSalary'] as num).toDouble(),
      absenceDays: (json['absenceDays'] as num).toDouble(),
      absenceAmount: (json['absenceAmount'] as num).toDouble(),
      taskAmount: (json['taskAmount'] as num).toDouble(),
      bonus: (json['bonus'] as num).toDouble(),
      deduction: (json['deduction'] as num).toDouble(),
      netAmount: (json['netAmount'] as num).toDouble(),
      note: json['note'] as String?,
      isPaid: json['isPaid'] as bool,
      paidOn: json['paidOn'] == null
          ? null
          : DateTime.parse(json['paidOn'] as String),
      paidByName: json['paidByName'] as String?,
      lines: (json['lines'] as List<dynamic>)
          .map((e) => PayslipLineResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      version: json['version'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdByName: json['createdByName'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      updatedByName: json['updatedByName'] as String?,
    );

Map<String, dynamic> _$PayslipResponseToJson(_PayslipResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tierId': instance.tierId,
      'fullName': instance.fullName,
      'month': instance.month,
      'mode': instance.mode,
      'baseSalary': instance.baseSalary,
      'absenceDays': instance.absenceDays,
      'absenceAmount': instance.absenceAmount,
      'taskAmount': instance.taskAmount,
      'bonus': instance.bonus,
      'deduction': instance.deduction,
      'netAmount': instance.netAmount,
      'note': instance.note,
      'isPaid': instance.isPaid,
      'paidOn': instance.paidOn?.toIso8601String(),
      'paidByName': instance.paidByName,
      'lines': instance.lines,
      'version': instance.version,
      'createdAt': instance.createdAt.toIso8601String(),
      'createdByName': instance.createdByName,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'updatedByName': instance.updatedByName,
    };
