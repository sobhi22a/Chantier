// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_batch_item_result.freezed.dart';
part 'cash_batch_item_result.g.dart';

/// Resultat d'une depense du lot : `applied`, `duplicate` (deja approuvee) ou `rejected` avec son code.
@Freezed()
abstract class CashBatchItemResult with _$CashBatchItemResult {
  const factory CashBatchItemResult({
    required String expenseId,
    required String status,
    required String? code,
  }) = _CashBatchItemResult;

  factory CashBatchItemResult.fromJson(Map<String, Object?> json) =>
      _$CashBatchItemResultFromJson(json);
}
