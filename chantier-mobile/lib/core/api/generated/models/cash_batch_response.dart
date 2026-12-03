// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_batch_item_result.dart';

part 'cash_batch_response.freezed.dart';
part 'cash_batch_response.g.dart';

@Freezed()
abstract class CashBatchResponse with _$CashBatchResponse {
  const factory CashBatchResponse({
    required List<CashBatchItemResult> results,
  }) = _CashBatchResponse;

  factory CashBatchResponse.fromJson(Map<String, Object?> json) =>
      _$CashBatchResponseFromJson(json);
}
