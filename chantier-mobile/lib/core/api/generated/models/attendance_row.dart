// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'attendance_mark_response.dart';
import 'payroll_person_kind.dart';

part 'attendance_row.freezed.dart';
part 'attendance_row.g.dart';

/// Une personne dans le pointage d'un mois.
@Freezed()
abstract class AttendanceRow with _$AttendanceRow {
  const factory AttendanceRow({
    required String tierId,
    required PayrollPersonKind kind,
    required String fullName,
    required bool isActive,

    /// Jours d'absence du mois (une demi-journée compte 0,5).
    required double absenceDays,

    /// Nombre de retards.
    required int lateCount,

    /// Jours qui ne sont pas des jours de présence.
    required List<AttendanceMarkResponse> marks,
  }) = _AttendanceRow;

  factory AttendanceRow.fromJson(Map<String, Object?> json) =>
      _$AttendanceRowFromJson(json);
}
