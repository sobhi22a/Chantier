// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'measure_unit.dart';
import 'work_task_line_body.dart';

part 'create_work_tasks_request.freezed.dart';
part 'create_work_tasks_request.g.dart';

/// Confier à une personne un métier sur une ou plusieurs zones : une tâche numérotée par zone.
@Freezed()
abstract class CreateWorkTasksRequest with _$CreateWorkTasksRequest {
  const factory CreateWorkTasksRequest({
    /// Personne, affectée au chantier.
    required String tierId,

    /// Métier de la tâche, parmi ceux de la personne.
    required String tradeId,

    /// Unité des quantités.
    required MeasureUnit? unit,

    /// Date prévue (complète).
    required DateTime? plannedDate,

    /// Une ligne par zone (1 à 100).
    required List<WorkTaskLineBody> lines,

    /// Date de fin, si le travail est déjà fait ; jamais dans le futur.
    DateTime? completedOn,

    /// Remarque.
    String? note,
  }) = _CreateWorkTasksRequest;

  factory CreateWorkTasksRequest.fromJson(Map<String, Object?> json) =>
      _$CreateWorkTasksRequestFromJson(json);
}
