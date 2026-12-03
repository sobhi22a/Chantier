// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_cancellation_response.dart';
import 'cash_expense_mark.dart';
import 'cash_expense_status.dart';
import 'cash_moved_ref.dart';
import 'cash_review_response.dart';

part 'cash_expense_response.freezed.dart';
part 'cash_expense_response.g.dart';

/// Depense telle que renvoyee par l'API. Tous les champs sont toujours ecrits (nuls compris).
@Freezed()
abstract class CashExpenseResponse with _$CashExpenseResponse {
  const factory CashExpenseResponse({
    required String id,
    required String? clientId,
    required DateTime? clientCreatedAt,
    required String cashBoxId,
    required String siteId,
    required String siteCode,
    required String holderUserId,
    required String holderName,

    /// Numero `DEC-nnn` du chantier, donne par le serveur ; jamais reutilise.
    required String number,
    required double amount,
    required DateTime date,
    required String categoryId,
    required String categoryNameFr,
    required String? categoryNameAr,
    required String? tierId,

    /// Nom de la personne payee (rempli par le serveur, 150 caracteres au plus) ou beneficiaire saisi.
    required String? beneficiaryName,
    required String? note,
    required String? noProofReasonCode,
    required CashExpenseStatus status,
    required CashReviewResponse? review,
    required String? holderReply,
    required CashCancellationResponse? cancellation,

    /// Depense recreee sur une autre caisse par « Mettre sur une autre caisse » (cette depense est alors annulee).
    required CashMovedRef? movedTo,

    /// Depense d'origine, quand celle-ci a ete creee par « Mettre sur une autre caisse ».
    required CashMovedRef? movedFrom,

    /// Photos dont le fichier est recu.
    required int photoCount,

    /// Photos annoncees dont le fichier n'est pas encore arrive.
    required int pendingPhotoCount,
    required List<CashExpenseMark> marks,
    required String version,
    required DateTime createdAt,
    required String? createdByName,
    required DateTime? updatedAt,
    required String? updatedByName,
  }) = _CashExpenseResponse;

  factory CashExpenseResponse.fromJson(Map<String, Object?> json) =>
      _$CashExpenseResponseFromJson(json);
}
