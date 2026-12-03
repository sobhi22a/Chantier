// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_box_mark.dart';
import 'cash_box_status.dart';

part 'cash_box_response.freezed.dart';
part 'cash_box_response.g.dart';

/// Caisse d'un chef sur un chantier. Tous les montants sont en DZD et calcules par le serveur ; le solde peut etre negatif.
/// Le code et le nom du chantier sont portes par la reponse : la direction voit des chantiers ou elle n'est pas affectee.
@Freezed()
abstract class CashBoxResponse with _$CashBoxResponse {
  const factory CashBoxResponse({
    required String id,
    required String? clientId,
    required String number,
    required String siteId,
    required String siteCode,
    required String siteName,
    required String? siteNameAr,
    required String holderUserId,
    required String holderName,
    required CashBoxStatus status,
    required DateTime openedOn,
    required DateTime? closedAt,
    required String? closedByName,
    required double? lowBalanceThreshold,
    required double balance,
    required double available,
    required double pendingFundingAmount,
    required double pendingReturnAmount,
    required double receivedAmount,
    required double returnedAmount,
    required double spentAmount,
    required int toControlCount,
    required double toControlAmount,
    required double rejectedAmount,
    required DateTime? lastHolderOperationAt,
    required List<CashBoxMark> marks,
    required String version,
    required DateTime createdAt,
    required String? createdByName,
  }) = _CashBoxResponse;

  factory CashBoxResponse.fromJson(Map<String, Object?> json) =>
      _$CashBoxResponseFromJson(json);
}
