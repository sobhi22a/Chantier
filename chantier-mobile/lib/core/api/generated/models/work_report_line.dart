// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity.dart';

part 'work_report_line.freezed.dart';
part 'work_report_line.g.dart';

/// Travail d'une personne dans un métier et une unité.
@Freezed()
abstract class WorkReportLine with _$WorkReportLine {
  const factory WorkReportLine({
    required String tradeId,
    required String tradeNameFr,
    required String? tradeNameAr,

    /// Terminé, réception comprise.
    required Quantity quantity,

    /// Dont réceptionné.
    required Quantity acceptedQuantity,
    required int taskCount,
    required int zoneCount,
  }) = _WorkReportLine;

  factory WorkReportLine.fromJson(Map<String, Object?> json) =>
      _$WorkReportLineFromJson(json);
}
