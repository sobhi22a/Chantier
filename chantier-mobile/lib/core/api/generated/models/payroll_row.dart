// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'pay_mode.dart';
import 'payroll_person_kind.dart';
import 'payslip_response.dart';

part 'payroll_row.freezed.dart';
part 'payroll_row.g.dart';

/// Une personne dans la paie d'un mois.
@Freezed()
abstract class PayrollRow with _$PayrollRow {
  const factory PayrollRow({
    required String tierId,
    required PayrollPersonKind kind,
    required String fullName,
    required bool isActive,
    required PayMode? mode,
    required double? monthlySalary,

    /// Tâches terminées jusqu'à la fin du mois et sur aucune fiche (paiement à la tâche).
    required int pendingTaskCount,

    /// Leur montant, pour celles qui ont un prix.
    required double pendingAmount,

    /// Tâches en attente sans prix unitaire.
    required int missingRateCount,

    /// Avances payées par les caisses ce mois-ci (date de la dépense ; ni rejetées ni annulées). Lecture seule : rien n'est retenu sur la fiche.
    required double cashAdvanceAmount,

    /// Jours d'absence pointés ce mois-ci (26 au plus) : ceux que reprend une nouvelle fiche au mois.
    required double attendanceAbsenceDays,
    required PayslipResponse? payslip,
  }) = _PayrollRow;

  factory PayrollRow.fromJson(Map<String, Object?> json) =>
      _$PayrollRowFromJson(json);
}
