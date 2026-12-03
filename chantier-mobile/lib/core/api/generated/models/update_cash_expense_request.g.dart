// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_cash_expense_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateCashExpenseRequest _$UpdateCashExpenseRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateCashExpenseRequest(
  version: json['version'] as String,
  amount: (json['amount'] as num).toDouble(),
  categoryId: json['categoryId'] as String,
  date: json['date'] == null ? null : DateTime.parse(json['date'] as String),
  tierId: json['tierId'] as String?,
  beneficiaryName: json['beneficiaryName'] as String?,
  note: json['note'] as String?,
  noProofReasonCode: json['noProofReasonCode'] as String?,
  withPhoto: json['withPhoto'] as bool?,
);

Map<String, dynamic> _$UpdateCashExpenseRequestToJson(
  _UpdateCashExpenseRequest instance,
) => <String, dynamic>{
  'version': instance.version,
  'amount': instance.amount,
  'categoryId': instance.categoryId,
  'date': instance.date?.toIso8601String(),
  'tierId': instance.tierId,
  'beneficiaryName': instance.beneficiaryName,
  'note': instance.note,
  'noProofReasonCode': instance.noProofReasonCode,
  'withPhoto': instance.withPhoto,
};
