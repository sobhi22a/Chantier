// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'work_task_status.dart';

part 'work_task_history.freezed.dart';
part 'work_task_history.g.dart';

/// Un changement de statut ou d'avancement.
@Freezed()
abstract class WorkTaskHistory with _$WorkTaskHistory {
  const factory WorkTaskHistory({
    required WorkTaskStatus? fromStatus,
    required WorkTaskStatus toStatus,
    required int? progress,
    required String? reason,
    required String? byName,
    required DateTime at,
  }) = _WorkTaskHistory;

  factory WorkTaskHistory.fromJson(Map<String, Object?> json) =>
      _$WorkTaskHistoryFromJson(json);
}
