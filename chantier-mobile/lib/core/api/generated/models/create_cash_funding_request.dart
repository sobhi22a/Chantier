// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payment_mode.dart';

part 'create_cash_funding_request.freezed.dart';
part 'create_cash_funding_request.g.dart';

/// Alimentation d'une caisse : le solde ne change qu'après la confirmation du chef.
@Freezed()
abstract class CreateCashFundingRequest with _$CreateCashFundingRequest {
  const factory CreateCashFundingRequest({
    /// Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.
    required String clientId,

    /// Montant en dinars, supérieur à 0, 2 décimales au plus.
    required double amount,

    /// `Cash` (espèces), `Cheque` ou `BankTransfer` (virement ou CCP).
    required PaymentMode? paymentMode,

    /// Obligatoire : date de remise complète, jamais future (heure d'Algérie) ; 400 `DATE_INVALIDE` sinon.
    DateTime? date,

    /// « Saisi le » de l'appareil : information seulement.
    DateTime? clientCreatedAt,

    /// Référence (n° de chèque...), 50 caractères au plus.
    String? reference,
    String? note,
  }) = _CreateCashFundingRequest;

  factory CreateCashFundingRequest.fromJson(Map<String, Object?> json) =>
      _$CreateCashFundingRequestFromJson(json);
}
