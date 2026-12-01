// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity.dart';
import 'task_on_payslip.dart';
import 'task_payment_history.dart';
import 'work_task_status.dart';
import 'work_task_zone.dart';

part 'payroll_task_response.freezed.dart';
part 'payroll_task_response.g.dart';

/// Une tâche d'une personne vue par la paie.
@Freezed()
abstract class PayrollTaskResponse with _$PayrollTaskResponse {
  const factory PayrollTaskResponse({
    required String taskId,
    required String taskNumber,
    required String siteId,
    required String siteName,
    required WorkTaskZone zone,
    required String tradeId,
    required String tradeNameFr,
    required String? tradeNameAr,
    required Quantity quantity,
    required WorkTaskStatus status,
    required int progress,
    required DateTime? completedOn,

    /// Part payée (fiches payées), en %.
    required int paidPercent,
    required bool isPaid,

    /// Part portée par les autres fiches, payées ou non : elle ne peut plus être choisie.
    required int otherPercent,

    /// Prix de la fiche du mois, sinon du dernier paiement, sinon du réglage.
    required double? suggestedUnitPrice,

    /// La tâche est déjà sur la fiche du mois.
    required TaskOnPayslip? onPayslip,

    /// Paiements, du plus ancien au plus récent.
    required List<TaskPaymentHistory> history,
  }) = _PayrollTaskResponse;

  factory PayrollTaskResponse.fromJson(Map<String, Object?> json) =>
      _$PayrollTaskResponseFromJson(json);
}
