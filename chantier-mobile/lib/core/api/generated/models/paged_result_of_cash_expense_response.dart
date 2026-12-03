// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_expense_response.dart';

part 'paged_result_of_cash_expense_response.freezed.dart';
part 'paged_result_of_cash_expense_response.g.dart';

/// Liste paginee par numero de page avec total (back-office seulement).
@Freezed()
abstract class PagedResultOfCashExpenseResponse
    with _$PagedResultOfCashExpenseResponse {
  const factory PagedResultOfCashExpenseResponse({
    required List<CashExpenseResponse> items,
    required int page,
    required int pageSize,
    required int totalCount,
  }) = _PagedResultOfCashExpenseResponse;

  factory PagedResultOfCashExpenseResponse.fromJson(
    Map<String, Object?> json,
  ) => _$PagedResultOfCashExpenseResponseFromJson(json);
}
