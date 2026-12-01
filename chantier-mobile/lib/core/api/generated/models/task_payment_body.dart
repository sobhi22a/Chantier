// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_payment_body.freezed.dart';
part 'task_payment_body.g.dart';

/// Une tâche choisie pour la fiche.
@Freezed()
abstract class TaskPaymentBody with _$TaskPaymentBody {
  const factory TaskPaymentBody({
    /// Tâche.
    required String taskId,

    /// Prix d'une unité en DZD pour cette tâche.
    required double unitPrice,

    /// Part du salaire de la tâche à payer sur cette fiche, en %.
    required int percent,

    /// Avancement de la tâche, en % ; absent : inchangé.
    int? progress,
  }) = _TaskPaymentBody;

  factory TaskPaymentBody.fromJson(Map<String, Object?> json) =>
      _$TaskPaymentBodyFromJson(json);
}
