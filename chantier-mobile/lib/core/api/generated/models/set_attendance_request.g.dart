// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_attendance_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SetAttendanceRequest _$SetAttendanceRequestFromJson(
  Map<String, dynamic> json,
) => _SetAttendanceRequest(
  type: json['type'] == null
      ? null
      : AttendanceType.fromJson(json['type'] as String),
  note: json['note'] as String?,
);

Map<String, dynamic> _$SetAttendanceRequestToJson(
  _SetAttendanceRequest instance,
) => <String, dynamic>{'type': instance.type, 'note': instance.note};
