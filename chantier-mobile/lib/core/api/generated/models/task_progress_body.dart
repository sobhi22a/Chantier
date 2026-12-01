// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_progress_body.freezed.dart';
part 'task_progress_body.g.dart';

/// Avancement d'une tâche.
@Freezed()
abstract class TaskProgressBody with _$TaskProgressBody {
  const factory TaskProgressBody({
    /// Pourcentage réalisé, de 0 à 100.
    required int progress,
  }) = _TaskProgressBody;

  factory TaskProgressBody.fromJson(Map<String, Object?> json) =>
      _$TaskProgressBodyFromJson(json);
}
