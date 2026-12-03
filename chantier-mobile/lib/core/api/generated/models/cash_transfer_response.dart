// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_cancellation_response.dart';
import 'cash_dispute_response.dart';
import 'cash_transfer_kind.dart';
import 'cash_transfer_mark.dart';
import 'cash_transfer_status.dart';
import 'payment_mode.dart';

part 'cash_transfer_response.freezed.dart';
part 'cash_transfer_response.g.dart';

@Freezed()
abstract class CashTransferResponse with _$CashTransferResponse {
  const factory CashTransferResponse({
    required String id,
    required String? clientId,
    required DateTime? clientCreatedAt,
    required String cashBoxId,
    required String siteId,
    required String siteCode,
    required CashTransferKind kind,
    required String number,
    required double amount,
    required DateTime date,
    required PaymentMode paymentMode,
    required String? reference,
    required String? note,
    required CashTransferStatus status,
    required bool observedByDirection,
    required CashDisputeResponse? dispute,
    required DateTime? confirmedAt,
    required String? confirmedByName,
    required CashCancellationResponse? cancellation,
    required List<CashTransferMark> marks,
    required String version,
    required DateTime createdAt,
    required String? createdByName,
  }) = _CashTransferResponse;

  factory CashTransferResponse.fromJson(Map<String, Object?> json) =>
      _$CashTransferResponseFromJson(json);
}
