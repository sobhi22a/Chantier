// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'payroll_bonus_request.freezed.dart';
part 'payroll_bonus_request.g.dart';

/// Ajouter une prime à toutes les fiches non payées d'un mois.
@Freezed()
abstract class PayrollBonusRequest with _$PayrollBonusRequest {
  const factory PayrollBonusRequest({
    /// Mois (`AAAA-MM`).
    required String month,

    /// Prime en DZD.
    required double amount,

    /// Identifiant de la saisie : le même envoi répété n'ajoute rien de plus.
    required String operationId,
  }) = _PayrollBonusRequest;

  factory PayrollBonusRequest.fromJson(Map<String, Object?> json) =>
      _$PayrollBonusRequestFromJson(json);
}
