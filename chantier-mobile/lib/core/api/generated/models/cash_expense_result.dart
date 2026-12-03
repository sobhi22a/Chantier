// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_box_response.dart';
import 'cash_expense_detail_response.dart';

part 'cash_expense_result.freezed.dart';
part 'cash_expense_result.g.dart';

@Freezed()
abstract class CashExpenseResult with _$CashExpenseResult {
  const factory CashExpenseResult({
    required CashExpenseDetailResponse expense,
    required List<CashBoxResponse> cashBoxes,
  }) = _CashExpenseResult;

  factory CashExpenseResult.fromJson(Map<String, Object?> json) =>
      _$CashExpenseResultFromJson(json);
}
