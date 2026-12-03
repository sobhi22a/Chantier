// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_box_response.dart';
import 'cash_closure_blockers.dart';
import 'cash_expense_response.dart';
import 'cash_transfer_response.dart';

part 'cash_box_detail_response.freezed.dart';
part 'cash_box_detail_response.g.dart';

/// Fiche d'une caisse. `pendingTransfers` : remises a confirmer ou contestees. `closureBlockers` : seulement avec le droit de gerer.
/// les caisses, sur une caisse ouverte.
@Freezed()
abstract class CashBoxDetailResponse with _$CashBoxDetailResponse {
  const factory CashBoxDetailResponse({
    required CashBoxResponse cashBox,
    required List<CashTransferResponse> pendingTransfers,
    required List<CashExpenseResponse> expensesToComplete,
    required List<CashExpenseResponse> recentlyRejected,
    required CashClosureBlockers? closureBlockers,
  }) = _CashBoxDetailResponse;

  factory CashBoxDetailResponse.fromJson(Map<String, Object?> json) =>
      _$CashBoxDetailResponseFromJson(json);
}
