// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'complete_task_body.freezed.dart';
part 'complete_task_body.g.dart';

/// Fin d'une tâche.
@Freezed()
abstract class CompleteTaskBody with _$CompleteTaskBody {
  const factory CompleteTaskBody({
    /// Date de fin réelle, jamais dans le futur.
    required DateTime? completedOn,
  }) = _CompleteTaskBody;

  factory CompleteTaskBody.fromJson(Map<String, Object?> json) =>
      _$CompleteTaskBodyFromJson(json);
}
