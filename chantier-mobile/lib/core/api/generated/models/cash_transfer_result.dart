// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_box_response.dart';
import 'cash_transfer_response.dart';

part 'cash_transfer_result.freezed.dart';
part 'cash_transfer_result.g.dart';

@Freezed()
abstract class CashTransferResult with _$CashTransferResult {
  const factory CashTransferResult({
    required CashTransferResponse transfer,
    required CashBoxResponse cashBox,
  }) = _CashTransferResult;

  factory CashTransferResult.fromJson(Map<String, Object?> json) =>
      _$CashTransferResultFromJson(json);
}
