// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_dispute_response.freezed.dart';
part 'cash_dispute_response.g.dart';

/// Contestation d'une remise par celui qui devait la recevoir.
@Freezed()
abstract class CashDisputeResponse with _$CashDisputeResponse {
  const factory CashDisputeResponse({
    required String reasonCode,
    required String? note,
    required double? receivedAmount,
    required String? byName,
    required DateTime at,
  }) = _CashDisputeResponse;

  factory CashDisputeResponse.fromJson(Map<String, Object?> json) =>
      _$CashDisputeResponseFromJson(json);
}
