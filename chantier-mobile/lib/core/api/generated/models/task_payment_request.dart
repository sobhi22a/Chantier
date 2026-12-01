// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'task_payment_body.dart';

part 'task_payment_request.freezed.dart';
part 'task_payment_request.g.dart';

/// Tâches de la fiche d'un mois ; la liste remplace celles déjà sur la fiche.
@Freezed()
abstract class TaskPaymentRequest with _$TaskPaymentRequest {
  const factory TaskPaymentRequest({
    /// Mois (`AAAA-MM`).
    required String? month,

    /// Tâches de la fiche.
    required List<TaskPaymentBody>? tasks,

    /// Version de la fiche du mois ; absente s'il n'y en a pas.
    String? slipVersion,
  }) = _TaskPaymentRequest;

  factory TaskPaymentRequest.fromJson(Map<String, Object?> json) =>
      _$TaskPaymentRequestFromJson(json);
}
