// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_cash_expenses_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApproveCashExpensesRequest _$ApproveCashExpensesRequestFromJson(
  Map<String, dynamic> json,
) => _ApproveCashExpensesRequest(
  items: (json['items'] as List<dynamic>)
      .map((e) => ApproveCashExpenseItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ApproveCashExpensesRequestToJson(
  _ApproveCashExpensesRequest instance,
) => <String, dynamic>{'items': instance.items};
