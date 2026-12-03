// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_moved_ref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashMovedRef _$CashMovedRefFromJson(Map<String, dynamic> json) =>
    _CashMovedRef(
      expenseId: json['expenseId'] as String,
      cashBoxId: json['cashBoxId'] as String,
      siteCode: json['siteCode'] as String,
      number: json['number'] as String,
    );

Map<String, dynamic> _$CashMovedRefToJson(_CashMovedRef instance) =>
    <String, dynamic>{
      'expenseId': instance.expenseId,
      'cashBoxId': instance.cashBoxId,
      'siteCode': instance.siteCode,
      'number': instance.number,
    };
