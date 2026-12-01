// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'payroll_task_response.dart';

part 'payroll_tasks_response.freezed.dart';
part 'payroll_tasks_response.g.dart';

/// Tâches d'une personne pour préparer la fiche d'un mois.
@Freezed()
abstract class PayrollTasksResponse with _$PayrollTasksResponse {
  const factory PayrollTasksResponse({
    required String tierId,
    required String month,

    /// Version de la fiche du mois ; absente s'il n'y en a pas.
    required String? slipVersion,

    /// La fiche du mois est payée : ses tâches ne changent plus.
    required bool slipIsPaid,
    required List<PayrollTaskResponse> items,
  }) = _PayrollTasksResponse;

  factory PayrollTasksResponse.fromJson(Map<String, Object?> json) =>
      _$PayrollTasksResponseFromJson(json);
}
