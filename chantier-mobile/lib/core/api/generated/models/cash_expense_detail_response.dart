// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cash_cancellation_response.dart';
import 'cash_expense_mark.dart';
import 'cash_expense_photo_item.dart';
import 'cash_expense_status.dart';
import 'cash_history_item.dart';
import 'cash_moved_ref.dart';
import 'cash_review_response.dart';

part 'cash_expense_detail_response.freezed.dart';
part 'cash_expense_detail_response.g.dart';

/// Depense avec ses photos et son historique. Constructeur <b>prive</b> (fabrique CashExpenseDetailResponse CashExpenseDetailResponse.From(CashExpenseResponse expense, IReadOnlyList&lt;CashExpensePhotoItem&gt; photos, IReadOnlyList&lt;CashHistoryItem&gt; history)) : un constructeur public a parametres ferait lire au.
/// generateur du contrat les seuls parametres comme « obligatoires », et les champs herites deviendraient tous facultatifs pour les clients.
@Freezed()
abstract class CashExpenseDetailResponse with _$CashExpenseDetailResponse {
  const factory CashExpenseDetailResponse({
    required double amount,
    required List<CashHistoryItem> history,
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
    required List<CashExpensePhotoItem> photos,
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
    required String? updatedByName,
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
    required CashReviewResponse? review,
  }) = _CashExpenseDetailResponse;

  factory CashExpenseDetailResponse.fromJson(Map<String, Object?> json) =>
      _$CashExpenseDetailResponseFromJson(json);
}
