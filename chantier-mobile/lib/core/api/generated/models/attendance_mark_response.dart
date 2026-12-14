// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'attendance_type.dart';

part 'attendance_mark_response.freezed.dart';
part 'attendance_mark_response.g.dart';

/// Un écart de pointage.
@Freezed()
abstract class AttendanceMarkResponse with _$AttendanceMarkResponse {
  const factory AttendanceMarkResponse({
    required DateTime date,
    required AttendanceType type,
    required String? note,

    /// Auteur de la dernière saisie.
    required String? recordedByName,

    /// Date de la dernière saisie.
    required DateTime recordedAt,
  }) = _AttendanceMarkResponse;

  factory AttendanceMarkResponse.fromJson(Map<String, Object?> json) =>
      _$AttendanceMarkResponseFromJson(json);
}
