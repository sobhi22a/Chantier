// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_skipped.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollSkipped _$PayrollSkippedFromJson(Map<String, dynamic> json) =>
    _PayrollSkipped(
      tierId: json['tierId'] as String,
      fullName: json['fullName'] as String,
      reason: PayrollSkipReason.fromJson(json['reason'] as String),
    );

Map<String, dynamic> _$PayrollSkippedToJson(_PayrollSkipped instance) =>
    <String, dynamic>{
      'tierId': instance.tierId,
      'fullName': instance.fullName,
      'reason': instance.reason,
    };
