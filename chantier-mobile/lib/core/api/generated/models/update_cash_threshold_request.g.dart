// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_cash_threshold_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateCashThresholdRequest _$UpdateCashThresholdRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateCashThresholdRequest(
  version: json['version'] as String,
  lowBalanceThreshold: (json['lowBalanceThreshold'] as num?)?.toDouble(),
);

Map<String, dynamic> _$UpdateCashThresholdRequestToJson(
  _UpdateCashThresholdRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'lowBalanceThreshold': instance.lowBalanceThreshold,
};
