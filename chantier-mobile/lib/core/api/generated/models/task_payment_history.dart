// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_payment_history.freezed.dart';
part 'task_payment_history.g.dart';

/// Un paiement (ou un paiement prévu) d'une part de tâche.
@Freezed()
abstract class TaskPaymentHistory with _$TaskPaymentHistory {
  const factory TaskPaymentHistory({
    required String payslipId,
    required String month,
    required int progress,
    required int percent,
    required double unitPrice,
    required double amount,

    /// `null` : la fiche n'est pas encore payée.
    required DateTime? paidOn,
    required String? paidByName,
  }) = _TaskPaymentHistory;

  factory TaskPaymentHistory.fromJson(Map<String, Object?> json) =>
      _$TaskPaymentHistoryFromJson(json);
}
