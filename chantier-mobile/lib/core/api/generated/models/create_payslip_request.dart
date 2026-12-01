// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_payslip_request.freezed.dart';
part 'create_payslip_request.g.dart';

/// Établir la fiche de paie d'une personne pour un mois.
@Freezed()
abstract class CreatePayslipRequest with _$CreatePayslipRequest {
  const factory CreatePayslipRequest({
    /// Personne.
    required String tierId,

    /// Mois payé (`AAAA-MM`).
    required String month,

    /// Jours d'absence (au mois), un jour = salaire / 26.
    double? absenceDays,

    /// Prime en DZD.
    double? bonus,

    /// Autre retenue en DZD (avance, casse…).
    double? deduction,

    /// Remarque.
    String? note,
  }) = _CreatePayslipRequest;

  factory CreatePayslipRequest.fromJson(Map<String, Object?> json) =>
      _$CreatePayslipRequestFromJson(json);
}
