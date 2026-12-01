// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_bonus_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollBonusRequest _$PayrollBonusRequestFromJson(Map<String, dynamic> json) =>
    _PayrollBonusRequest(
      month: json['month'] as String,
      amount: (json['amount'] as num).toDouble(),
      operationId: json['operationId'] as String,
    );

Map<String, dynamic> _$PayrollBonusRequestToJson(
  _PayrollBonusRequest instance,
) => <String, dynamic>{
  'month': instance.month,
  'amount': instance.amount,
  'operationId': instance.operationId,
};
