// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_cash_expense_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MoveCashExpenseRequest _$MoveCashExpenseRequestFromJson(
  Map<String, dynamic> json,
) => _MoveCashExpenseRequest(
  targetCashBoxId: json['targetCashBoxId'] as String,
  newClientId: json['newClientId'] as String,
  tierId: json['tierId'] as String?,
);

Map<String, dynamic> _$MoveCashExpenseRequestToJson(
  _MoveCashExpenseRequest instance,
) => <String, dynamic>{
  'targetCashBoxId': instance.targetCashBoxId,
  'newClientId': instance.newClientId,
  'tierId': instance.tierId,
};
