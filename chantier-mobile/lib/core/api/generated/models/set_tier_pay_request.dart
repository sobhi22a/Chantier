// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'pay_mode.dart';
import 'pay_rate_body.dart';
import 'task_payment_request.dart';

part 'set_tier_pay_request.freezed.dart';
part 'set_tier_pay_request.g.dart';

/// Façon de payer une personne.
@Freezed()
abstract class SetTierPayRequest with _$SetTierPayRequest {
  const factory SetTierPayRequest({
    /// Au mois ou à la tâche.
    required PayMode? mode,

    /// Version lue avec le réglage ; absente pour le premier réglage.
    String? version,

    /// Salaire mensuel en DZD (au mois).
    double? monthlySalary,

    /// Tâches terminées à partir de cette date (à la tâche).
    DateTime? taskPayFrom,

    /// Prix unitaires (à la tâche).
    List<PayRateBody>? rates,

    /// Tâches à mettre sur la fiche d'un mois (à la tâche) ; absent : aucune fiche ne change.
    TaskPaymentRequest? payment,
  }) = _SetTierPayRequest;

  factory SetTierPayRequest.fromJson(Map<String, Object?> json) =>
      _$SetTierPayRequestFromJson(json);
}
