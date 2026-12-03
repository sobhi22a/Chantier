// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_cash_expense_request.freezed.dart';
part 'update_cash_expense_request.g.dart';

/// Correction d'une dépense : <b>remplacement complet</b> des champs (un champ absent est vidé).
@Freezed()
abstract class UpdateCashExpenseRequest with _$UpdateCashExpenseRequest {
  const factory UpdateCashExpenseRequest({
    /// Version de la dépense lue (elle change aussi à l'ajout d'une photo).
    required String version,

    /// Montant en dinars, supérieur à 0, 2 décimales au plus. Un dépassement du solde n'est jamais refusé.
    required double amount,
    required String categoryId,

    /// Obligatoire : date de la dépense, complète, jamais future (heure d'Algérie), sans limite dans le passé ; 400 `DATE_INVALIDE` sinon.
    DateTime? date,

    /// Personne payée du chantier de la caisse : obligatoire pour une catégorie `requiresPerson`, refusée sinon.
    String? tierId,

    /// Bénéficiaire en texte libre (100 caractères au plus) ; remplacé par le nom de la personne quand `tierId` est donné.
    String? beneficiaryName,

    /// Obligatoire pour une catégorie `requiresNote` et avec le motif « sans reçu » `Other`.
    String? note,

    /// Motif « sans reçu » de la liste `noProof` ; obligatoire sans photo.
    String? noProofReasonCode,

    /// `true` : une photo va suivre (422 `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` sans photo ni motif).
    bool? withPhoto,
  }) = _UpdateCashExpenseRequest;

  factory UpdateCashExpenseRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateCashExpenseRequestFromJson(json);
}
