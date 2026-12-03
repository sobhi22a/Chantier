// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cash_cancellation_response.freezed.dart';
part 'cash_cancellation_response.g.dart';

/// Annulation (`reasonCode` absent pour une remise : le motif est le texte `note`).
@Freezed()
abstract class CashCancellationResponse with _$CashCancellationResponse {
  const factory CashCancellationResponse({
    required String? reasonCode,
    required String? note,
    required String? byName,
    required DateTime at,
  }) = _CashCancellationResponse;

  factory CashCancellationResponse.fromJson(Map<String, Object?> json) =>
      _$CashCancellationResponseFromJson(json);
}
