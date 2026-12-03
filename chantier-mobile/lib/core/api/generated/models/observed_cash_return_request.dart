// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payment_mode.dart';

part 'observed_cash_return_request.freezed.dart';
part 'observed_cash_return_request.g.dart';

/// Restitution constatée par la direction (chef absent) : créée confirmée, avec une remarque obligatoire.
@Freezed()
abstract class ObservedCashReturnRequest with _$ObservedCashReturnRequest {
  const factory ObservedCashReturnRequest({
    /// Pourquoi la direction constate cette restitution (le champ `note` n'est pas utilisé).
    required String reasonNote,

    /// Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.
    required String clientId,

    /// Montant en dinars, supérieur à 0, 2 décimales au plus.
    required double amount,

    /// `Cash` (espèces), `Cheque` ou `BankTransfer` (virement ou CCP).
    required PaymentMode? paymentMode,

    /// Obligatoire : date de remise complète, jamais future (heure d'Algérie).
    DateTime? date,

    /// « Saisi le » de l'appareil : information seulement.
    DateTime? clientCreatedAt,

    /// Référence (n° de chèque...), 50 caractères au plus.
    String? reference,
    String? note,
  }) = _ObservedCashReturnRequest;

  factory ObservedCashReturnRequest.fromJson(Map<String, Object?> json) =>
      _$ObservedCashReturnRequestFromJson(json);
}
