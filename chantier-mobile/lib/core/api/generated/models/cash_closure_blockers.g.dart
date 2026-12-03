// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_closure_blockers.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashClosureBlockers _$CashClosureBlockersFromJson(Map<String, dynamic> json) =>
    _CashClosureBlockers(
      balance: (json['balance'] as num).toDouble(),
      pendingTransfers: (json['pendingTransfers'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      expensesToControl: (json['expensesToControl'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$CashClosureBlockersToJson(
  _CashClosureBlockers instance,
) => <String, dynamic>{
  'balance': instance.balance,
  'pendingTransfers': instance.pendingTransfers,
  'expensesToControl': instance.expensesToControl,
};
