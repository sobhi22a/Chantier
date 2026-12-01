// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_on_payslip.freezed.dart';
part 'task_on_payslip.g.dart';

/// La tâche sur la fiche du mois demandé.
@Freezed()
abstract class TaskOnPayslip with _$TaskOnPayslip {
  const factory TaskOnPayslip({
    required int percent,
    required double unitPrice,
    required double amount,
  }) = _TaskOnPayslip;

  factory TaskOnPayslip.fromJson(Map<String, Object?> json) =>
      _$TaskOnPayslipFromJson(json);
}
