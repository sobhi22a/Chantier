// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'attendance_row.dart';

part 'attendance_month_response.freezed.dart';
part 'attendance_month_response.g.dart';

@Freezed()
abstract class AttendanceMonthResponse with _$AttendanceMonthResponse {
  const factory AttendanceMonthResponse({
    /// Mois (`AAAA-MM`).
    required String month,

    /// Date du jour à Alger : aucun pointage après elle.
    required DateTime today,
    required List<AttendanceRow> rows,
  }) = _AttendanceMonthResponse;

  factory AttendanceMonthResponse.fromJson(Map<String, Object?> json) =>
      _$AttendanceMonthResponseFromJson(json);
}
