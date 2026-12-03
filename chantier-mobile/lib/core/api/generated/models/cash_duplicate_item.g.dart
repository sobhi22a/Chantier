// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_duplicate_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashDuplicateItem _$CashDuplicateItemFromJson(Map<String, dynamic> json) =>
    _CashDuplicateItem(
      expenseId: json['expenseId'] as String,
      cashBoxId: json['cashBoxId'] as String,
      siteCode: json['siteCode'] as String,
      number: json['number'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$CashDuplicateItemToJson(_CashDuplicateItem instance) =>
    <String, dynamic>{
      'expenseId': instance.expenseId,
      'cashBoxId': instance.cashBoxId,
      'siteCode': instance.siteCode,
      'number': instance.number,
      'amount': instance.amount,
      'date': instance.date.toIso8601String(),
    };
