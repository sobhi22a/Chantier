// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity.dart';
import 'work_task_history.dart';
import 'work_task_status.dart';
import 'work_task_zone.dart';

part 'work_task_response.freezed.dart';
part 'work_task_response.g.dart';

/// Tâche d'un chantier.
@Freezed()
abstract class WorkTaskResponse with _$WorkTaskResponse {
  const factory WorkTaskResponse({
    required String id,
    required String siteId,
    required String? clientId,

    /// Numéro du chantier (`T-001`).
    required String number,
    required WorkTaskZone zone,
    required String tierId,
    required String workerName,
    required String tradeId,
    required String tradeNameFr,
    required String? tradeNameAr,

    /// Quantité à réaliser ou réalisée, avec son unité.
    required Quantity quantity,
    required DateTime plannedDate,

    /// Date de fin réelle.
    required DateTime? completedOn,
    required WorkTaskStatus status,

    /// Avancement en % (0 à 100).
    required int progress,

    /// La tâche est sur une fiche de paie : elle ne se modifie ni ne s'annule.
    required bool inPayslip,

    /// Part déjà payée, en % ; 100 : la tâche est payée.
    required int paidPercent,
    required String? note,
    required String? cancelReason,
    required List<WorkTaskHistory> history,
    required String version,
    required DateTime createdAt,
    required String? createdByName,
    required DateTime? updatedAt,
    required String? updatedByName,
  }) = _WorkTaskResponse;

  factory WorkTaskResponse.fromJson(Map<String, Object?> json) =>
      _$WorkTaskResponseFromJson(json);
}
