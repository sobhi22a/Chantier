// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_box_mark.dart';
import 'cash_box_response.dart';

part 'cash_holder_response.freezed.dart';
part 'cash_holder_response.g.dart';

/// Une ligne par chef, ses totaux (soldes negatifs compris) et le detail par caisse.
@Freezed()
abstract class CashHolderResponse with _$CashHolderResponse {
  const factory CashHolderResponse({
    required String holderUserId,
    required String holderName,
    required int openBoxCount,
    required double receivedAmount,
    required double returnedAmount,
    required double spentAmount,
    required double balance,
    required double available,
    required int toControlCount,
    required double toControlAmount,
    required double rejectedAmount,
    required List<CashBoxMark> marks,
    required List<CashBoxResponse> boxes,
  }) = _CashHolderResponse;

  factory CashHolderResponse.fromJson(Map<String, Object?> json) =>
      _$CashHolderResponseFromJson(json);
}
