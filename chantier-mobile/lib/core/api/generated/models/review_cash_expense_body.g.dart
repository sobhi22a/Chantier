// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_cash_expense_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReviewCashExpenseBody _$ReviewCashExpenseBodyFromJson(
  Map<String, dynamic> json,
) => _ReviewCashExpenseBody(
  version: json['version'] as String,
  reasonCode: json['reasonCode'] as String?,
  reasonNote: json['reasonNote'] as String?,
);

Map<String, dynamic> _$ReviewCashExpenseBodyToJson(
  _ReviewCashExpenseBody instance,
) => <String, dynamic>{
  'version': instance.version,
  'reasonCode': instance.reasonCode,
  'reasonNote': instance.reasonNote,
};
