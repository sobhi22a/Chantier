// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_payslip_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayPayslipRequest _$PayPayslipRequestFromJson(Map<String, dynamic> json) =>
    _PayPayslipRequest(
      version: json['version'] as String,
      paidOn: json['paidOn'] == null
          ? null
          : DateTime.parse(json['paidOn'] as String),
    );

Map<String, dynamic> _$PayPayslipRequestToJson(_PayPayslipRequest instance) =>
    <String, dynamic>{
      'version': instance.version,
      'paidOn': instance.paidOn?.toIso8601String(),
    };
