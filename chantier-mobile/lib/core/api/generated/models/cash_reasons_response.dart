// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_reasons_response.freezed.dart';
part 'cash_reasons_response.g.dart';

@Freezed()
abstract class CashReasonsResponse with _$CashReasonsResponse {
  const factory CashReasonsResponse({
    required List<String> noProof,
    required List<String> expenseCancellation,
    required List<String> expenseRejection,
    required List<String> fundingDispute,
  }) = _CashReasonsResponse;

  factory CashReasonsResponse.fromJson(Map<String, Object?> json) =>
      _$CashReasonsResponseFromJson(json);
}
