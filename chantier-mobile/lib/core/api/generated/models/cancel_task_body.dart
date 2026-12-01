// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cancel_task_body.freezed.dart';
part 'cancel_task_body.g.dart';

/// Annulation d'une tâche.
@Freezed()
abstract class CancelTaskBody with _$CancelTaskBody {
  const factory CancelTaskBody({
    /// Motif obligatoire.
    required String reason,
  }) = _CancelTaskBody;

  factory CancelTaskBody.fromJson(Map<String, Object?> json) =>
      _$CancelTaskBodyFromJson(json);
}
