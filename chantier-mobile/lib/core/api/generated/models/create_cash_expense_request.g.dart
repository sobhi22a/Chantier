// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_cash_expense_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateCashExpenseRequest _$CreateCashExpenseRequestFromJson(
  Map<String, dynamic> json,
) => _CreateCashExpenseRequest(
  clientId: json['clientId'] as String,
  amount: (json['amount'] as num).toDouble(),
  categoryId: json['categoryId'] as String,
  clientCreatedAt: json['clientCreatedAt'] == null
      ? null
      : DateTime.parse(json['clientCreatedAt'] as String),
  date: json['date'] == null ? null : DateTime.parse(json['date'] as String),
  tierId: json['tierId'] as String?,
  beneficiaryName: json['beneficiaryName'] as String?,
  note: json['note'] as String?,
  noProofReasonCode: json['noProofReasonCode'] as String?,
  withPhoto: json['withPhoto'] as bool?,
);

Map<String, dynamic> _$CreateCashExpenseRequestToJson(
  _CreateCashExpenseRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'amount': instance.amount,
  'categoryId': instance.categoryId,
  'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
  'date': instance.date?.toIso8601String(),
  'tierId': instance.tierId,
  'beneficiaryName': instance.beneficiaryName,
  'note': instance.note,
  'noProofReasonCode': instance.noProofReasonCode,
  'withPhoto': instance.withPhoto,
};
