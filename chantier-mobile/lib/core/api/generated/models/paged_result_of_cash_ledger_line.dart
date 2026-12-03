// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_ledger_line.dart';

part 'paged_result_of_cash_ledger_line.freezed.dart';
part 'paged_result_of_cash_ledger_line.g.dart';

/// Liste paginee par numero de page avec total (back-office seulement).
@Freezed()
abstract class PagedResultOfCashLedgerLine with _$PagedResultOfCashLedgerLine {
  const factory PagedResultOfCashLedgerLine({
    required List<CashLedgerLine> items,
    required int page,
    required int pageSize,
    required int totalCount,
  }) = _PagedResultOfCashLedgerLine;

  factory PagedResultOfCashLedgerLine.fromJson(Map<String, Object?> json) =>
      _$PagedResultOfCashLedgerLineFromJson(json);
}
