// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_tier_pay_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SetTierPayRequest _$SetTierPayRequestFromJson(
  Map<String, dynamic> json,
) => _SetTierPayRequest(
  mode: json['mode'] == null ? null : PayMode.fromJson(json['mode'] as String),
  version: json['version'] as String?,
  monthlySalary: (json['monthlySalary'] as num?)?.toDouble(),
  taskPayFrom: json['taskPayFrom'] == null
      ? null
      : DateTime.parse(json['taskPayFrom'] as String),
  rates: (json['rates'] as List<dynamic>?)
      ?.map((e) => PayRateBody.fromJson(e as Map<String, dynamic>))
      .toList(),
  payment: json['payment'] == null
      ? null
      : TaskPaymentRequest.fromJson(json['payment'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SetTierPayRequestToJson(_SetTierPayRequest instance) =>
    <String, dynamic>{
      'mode': instance.mode,
      'version': instance.version,
      'monthlySalary': instance.monthlySalary,
      'taskPayFrom': instance.taskPayFrom?.toIso8601String(),
      'rates': instance.rates,
      'payment': instance.payment,
    };
