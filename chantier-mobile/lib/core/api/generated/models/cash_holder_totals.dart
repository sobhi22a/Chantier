// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_holder_totals.freezed.dart';
part 'cash_holder_totals.g.dart';

/// Montants additionnes de plusieurs caisses (vue par chef et total general).
@Freezed()
abstract class CashHolderTotals with _$CashHolderTotals {
  const factory CashHolderTotals({
    required int openBoxCount,
    required double receivedAmount,
    required double returnedAmount,
    required double spentAmount,
    required double balance,
    required double available,
    required int toControlCount,
    required double toControlAmount,
    required double rejectedAmount,
  }) = _CashHolderTotals;

  factory CashHolderTotals.fromJson(Map<String, Object?> json) =>
      _$CashHolderTotalsFromJson(json);
}
