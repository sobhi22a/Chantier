// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'attendance_type.dart';

part 'set_attendance_request.freezed.dart';
part 'set_attendance_request.g.dart';

/// Écart de pointage d'une personne à une date.
@Freezed()
abstract class SetAttendanceRequest with _$SetAttendanceRequest {
  const factory SetAttendanceRequest({
    /// Absent, demi-journée ou retard.
    required AttendanceType? type,

    /// Motif ou remarque.
    String? note,
  }) = _SetAttendanceRequest;

  factory SetAttendanceRequest.fromJson(Map<String, Object?> json) =>
      _$SetAttendanceRequestFromJson(json);
}
