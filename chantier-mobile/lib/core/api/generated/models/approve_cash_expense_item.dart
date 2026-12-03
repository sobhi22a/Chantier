// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'approve_cash_expense_item.freezed.dart';
part 'approve_cash_expense_item.g.dart';

/// Une dépense du lot à approuver.
@Freezed()
abstract class ApproveCashExpenseItem with _$ApproveCashExpenseItem {
  const factory ApproveCashExpenseItem({
    required String expenseId,
    required String version,
  }) = _ApproveCashExpenseItem;

  factory ApproveCashExpenseItem.fromJson(Map<String, Object?> json) =>
      _$ApproveCashExpenseItemFromJson(json);
}
