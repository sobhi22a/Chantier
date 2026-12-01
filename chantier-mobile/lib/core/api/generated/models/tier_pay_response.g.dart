// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tier_pay_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TierPayResponse _$TierPayResponseFromJson(Map<String, dynamic> json) =>
    _TierPayResponse(
      tierId: json['tierId'] as String,
      fullName: json['fullName'] as String,
      mode: json['mode'] == null
          ? null
          : PayMode.fromJson(json['mode'] as String),
      monthlySalary: (json['monthlySalary'] as num?)?.toDouble(),
      taskPayFrom: json['taskPayFrom'] == null
          ? null
          : DateTime.parse(json['taskPayFrom'] as String),
      rates: (json['rates'] as List<dynamic>)
          .map((e) => PayRateResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      missingRates: (json['missingRates'] as List<dynamic>)
          .map((e) => MissingRateResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      version: json['version'] as String?,
    );

Map<String, dynamic> _$TierPayResponseToJson(_TierPayResponse instance) =>
    <String, dynamic>{
      'tierId': instance.tierId,
      'fullName': instance.fullName,
      'mode': instance.mode,
      'monthlySalary': instance.monthlySalary,
      'taskPayFrom': instance.taskPayFrom?.toIso8601String(),
      'rates': instance.rates,
      'missingRates': instance.missingRates,
      'version': instance.version,
    };
