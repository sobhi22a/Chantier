// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_cash_expense_request.freezed.dart';
part 'create_cash_expense_request.g.dart';

/// Nouvelle dépense sur la caisse de la route.
@Freezed()
abstract class CreateCashExpenseRequest with _$CreateCashExpenseRequest {
  const factory CreateCashExpenseRequest({
    /// Identifiant généré par le client : un renvoi donne 200 et la même dépense, sans nouveau numéro.
    required String clientId,

    /// Montant en dinars, supérieur à 0, 2 décimales au plus. Un dépassement du solde n'est jamais refusé.
    required double amount,
    required String categoryId,

    /// « Saisi le » de l'appareil : information seulement.
    DateTime? clientCreatedAt,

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
  }) = _CreateCashExpenseRequest;

  factory CreateCashExpenseRequest.fromJson(Map<String, Object?> json) =>
      _$CreateCashExpenseRequestFromJson(json);
}
