// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'missing_rate_response.dart';
import 'pay_mode.dart';
import 'pay_rate_response.dart';

part 'tier_pay_response.freezed.dart';
part 'tier_pay_response.g.dart';

/// Réglage de paie d'une personne.
@Freezed()
abstract class TierPayResponse with _$TierPayResponse {
  const factory TierPayResponse({
    required String tierId,
    required String fullName,

    /// `null` : pas encore réglé.
    required PayMode? mode,

    /// Salaire mensuel (paiement au mois).
    required double? monthlySalary,

    /// Paiement à la tâche : tâches terminées à partir de cette date.
    required DateTime? taskPayFrom,
    required List<PayRateResponse> rates,

    /// Travaux de la personne, non payés, sans prix unitaire.
    required List<MissingRateResponse> missingRates,

    /// Absente tant que rien n'est réglé.
    required String? version,
  }) = _TierPayResponse;

  factory TierPayResponse.fromJson(Map<String, Object?> json) =>
      _$TierPayResponseFromJson(json);
}
