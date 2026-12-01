// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity.dart';

part 'payslip_line_response.freezed.dart';
part 'payslip_line_response.g.dart';

/// Une part de tâche payée.
@Freezed()
abstract class PayslipLineResponse with _$PayslipLineResponse {
  const factory PayslipLineResponse({
    required String taskId,
    required String taskNumber,
    required String siteId,
    required String siteName,
    required String tradeNameFr,
    required String? tradeNameAr,
    required Quantity quantity,
    required double unitPrice,

    /// Avancement de la tâche à la saisie, en %.
    required int progress,

    /// Part du salaire de la tâche sur cette fiche, en %.
    required int percent,
    required double amount,
    required DateTime? completedOn,
  }) = _PayslipLineResponse;

  factory PayslipLineResponse.fromJson(Map<String, Object?> json) =>
      _$PayslipLineResponseFromJson(json);
}
