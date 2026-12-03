// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_ledger_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashLedgerLine _$CashLedgerLineFromJson(Map<String, dynamic> json) =>
    _CashLedgerLine(
      kind: CashLedgerKind.fromJson(json['kind'] as String),
      id: json['id'] as String,
      number: json['number'] as String,
      date: DateTime.parse(json['date'] as String),
      categoryId: json['categoryId'] as String?,
      categoryNameFr: json['categoryNameFr'] as String?,
      categoryNameAr: json['categoryNameAr'] as String?,
      beneficiaryName: json['beneficiaryName'] as String?,
      amount: (json['amount'] as num).toDouble(),
      effect: (json['effect'] as num).toDouble(),
      balanceAfter: (json['balanceAfter'] as num).toDouble(),
      status: json['status'] as String,
      marks: (json['marks'] as List<dynamic>)
          .map((e) => CashExpenseMark.fromJson(e as String))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CashLedgerLineToJson(_CashLedgerLine instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'id': instance.id,
      'number': instance.number,
      'date': instance.date.toIso8601String(),
      'categoryId': instance.categoryId,
      'categoryNameFr': instance.categoryNameFr,
      'categoryNameAr': instance.categoryNameAr,
      'beneficiaryName': instance.beneficiaryName,
      'amount': instance.amount,
      'effect': instance.effect,
      'balanceAfter': instance.balanceAfter,
      'status': instance.status,
      'marks': instance.marks,
      'createdAt': instance.createdAt.toIso8601String(),
    };
