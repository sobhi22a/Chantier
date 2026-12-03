// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_holder_totals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashHolderTotals _$CashHolderTotalsFromJson(Map<String, dynamic> json) =>
    _CashHolderTotals(
      openBoxCount: (json['openBoxCount'] as num).toInt(),
      receivedAmount: (json['receivedAmount'] as num).toDouble(),
      returnedAmount: (json['returnedAmount'] as num).toDouble(),
      spentAmount: (json['spentAmount'] as num).toDouble(),
      balance: (json['balance'] as num).toDouble(),
      available: (json['available'] as num).toDouble(),
      toControlCount: (json['toControlCount'] as num).toInt(),
      toControlAmount: (json['toControlAmount'] as num).toDouble(),
      rejectedAmount: (json['rejectedAmount'] as num).toDouble(),
    );

Map<String, dynamic> _$CashHolderTotalsToJson(_CashHolderTotals instance) =>
    <String, dynamic>{
      'openBoxCount': instance.openBoxCount,
      'receivedAmount': instance.receivedAmount,
      'returnedAmount': instance.returnedAmount,
      'spentAmount': instance.spentAmount,
      'balance': instance.balance,
      'available': instance.available,
      'toControlCount': instance.toControlCount,
      'toControlAmount': instance.toControlAmount,
      'rejectedAmount': instance.rejectedAmount,
    };
