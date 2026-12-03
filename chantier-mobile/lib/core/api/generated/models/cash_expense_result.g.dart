// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_expense_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashExpenseResult _$CashExpenseResultFromJson(Map<String, dynamic> json) =>
    _CashExpenseResult(
      expense: CashExpenseDetailResponse.fromJson(
        json['expense'] as Map<String, dynamic>,
      ),
      cashBoxes: (json['cashBoxes'] as List<dynamic>)
          .map((e) => CashBoxResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CashExpenseResultToJson(_CashExpenseResult instance) =>
    <String, dynamic>{
      'expense': instance.expense,
      'cashBoxes': instance.cashBoxes,
    };
