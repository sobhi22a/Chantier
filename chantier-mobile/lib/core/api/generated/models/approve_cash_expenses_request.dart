// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'approve_cash_expense_item.dart';

part 'approve_cash_expenses_request.freezed.dart';
part 'approve_cash_expenses_request.g.dart';

/// Approbation de 1 à 50 dépenses, chacune dans sa transaction.
@Freezed()
abstract class ApproveCashExpensesRequest with _$ApproveCashExpensesRequest {
  const factory ApproveCashExpensesRequest({
    required List<ApproveCashExpenseItem> items,
  }) = _ApproveCashExpensesRequest;

  factory ApproveCashExpensesRequest.fromJson(Map<String, Object?> json) =>
      _$ApproveCashExpensesRequestFromJson(json);
}
