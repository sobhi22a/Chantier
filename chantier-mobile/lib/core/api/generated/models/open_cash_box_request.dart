// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payment_mode.dart';

part 'open_cash_box_request.freezed.dart';
part 'open_cash_box_request.g.dart';

/// Ouverture d'une caisse avec sa première alimentation, à confirmer par le chef.
@Freezed()
abstract class OpenCashBoxRequest with _$OpenCashBoxRequest {
  const factory OpenCashBoxRequest({
    /// Chef de chantier actif, affecté au chantier.
    required String holderUserId,

    /// Chantier non archivé, sans caisse ouverte pour ce chef. Il ne change jamais.
    required String siteId,

    /// Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.
    required String clientId,

    /// Montant en dinars, supérieur à 0, 2 décimales au plus.
    required double amount,

    /// `Cash` (espèces), `Cheque` ou `BankTransfer` (virement ou CCP).
    required PaymentMode? paymentMode,

    /// Date de remise complète, jamais future (heure d'Algérie) ; absente : aujourd'hui.
    DateTime? date,

    /// Seuil « solde bas », facultatif (0 ou plus).
    double? lowBalanceThreshold,

    /// « Saisi le » de l'appareil : information seulement.
    DateTime? clientCreatedAt,

    /// Référence (n° de chèque...), 50 caractères au plus.
    String? reference,
    String? note,
  }) = _OpenCashBoxRequest;

  factory OpenCashBoxRequest.fromJson(Map<String, Object?> json) =>
      _$OpenCashBoxRequestFromJson(json);
}
