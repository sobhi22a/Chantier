// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity.dart';
import 'work_report_worker.dart';

part 'work_report_response.freezed.dart';
part 'work_report_response.g.dart';

/// Récapitulatif du travail réalisé sur un chantier, pour un mois ou depuis son début.
@Freezed()
abstract class WorkReportResponse with _$WorkReportResponse {
  const factory WorkReportResponse({
    required String siteId,

    /// Mois demandé (`AAAA-MM`) ; `null` = tout le chantier.
    required String? month,
    required List<WorkReportWorker> workers,
    required List<Quantity> totals,
  }) = _WorkReportResponse;

  factory WorkReportResponse.fromJson(Map<String, Object?> json) =>
      _$WorkReportResponseFromJson(json);
}
