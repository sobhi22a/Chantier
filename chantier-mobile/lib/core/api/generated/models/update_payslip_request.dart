// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_payslip_request.freezed.dart';
part 'update_payslip_request.g.dart';

/// Modifier une fiche non payée ; ses tâches ne changent pas.
@Freezed()
abstract class UpdatePayslipRequest with _$UpdatePayslipRequest {
  const factory UpdatePayslipRequest({
    /// Version lue avec la fiche.
    required String version,

    /// Jours d'absence.
    double? absenceDays,

    /// Prime.
    double? bonus,

    /// Autre retenue.
    double? deduction,

    /// Remarque.
    String? note,
  }) = _UpdatePayslipRequest;

  factory UpdatePayslipRequest.fromJson(Map<String, Object?> json) =>
      _$UpdatePayslipRequestFromJson(json);
}
