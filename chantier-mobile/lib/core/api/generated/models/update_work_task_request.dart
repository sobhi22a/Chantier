// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';

part 'update_work_task_request.freezed.dart';
part 'update_work_task_request.g.dart';

/// Modification d'une tâche non réceptionnée ni annulée.
@Freezed()
abstract class UpdateWorkTaskRequest with _$UpdateWorkTaskRequest {
  const factory UpdateWorkTaskRequest({
    /// Version lue avec la tâche ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Zone.
    required String zoneId,

    /// Personne.
    required String tierId,

    /// Métier.
    required String tradeId,

    /// Quantité.
    required double quantity,

    /// Unité.
    required MeasureUnit? unit,

    /// Date prévue.
    required DateTime? plannedDate,

    /// Date de fin (tâche terminée seulement) ; absente : inchangée.
    DateTime? completedOn,

    /// Remarque.
    String? note,
  }) = _UpdateWorkTaskRequest;

  factory UpdateWorkTaskRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateWorkTaskRequestFromJson(json);
}
