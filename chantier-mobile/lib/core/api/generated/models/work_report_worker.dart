// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity.dart';
import 'work_report_line.dart';

part 'work_report_worker.freezed.dart';
part 'work_report_worker.g.dart';

/// Travail d'une personne : détail par métier et totaux par unité (des unités différentes ne s'additionnent jamais).
@Freezed()
abstract class WorkReportWorker with _$WorkReportWorker {
  const factory WorkReportWorker({
    required String tierId,
    required String fullName,
    required int taskCount,
    required int zoneCount,
    required List<WorkReportLine> lines,
    required List<Quantity> totals,
  }) = _WorkReportWorker;

  factory WorkReportWorker.fromJson(Map<String, Object?> json) =>
      _$WorkReportWorkerFromJson(json);
}
