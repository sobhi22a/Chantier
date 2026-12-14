// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_mark_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttendanceMarkResponse _$AttendanceMarkResponseFromJson(
  Map<String, dynamic> json,
) => _AttendanceMarkResponse(
  date: DateTime.parse(json['date'] as String),
  type: AttendanceType.fromJson(json['type'] as String),
  note: json['note'] as String?,
  recordedByName: json['recordedByName'] as String?,
  recordedAt: DateTime.parse(json['recordedAt'] as String),
);

Map<String, dynamic> _$AttendanceMarkResponseToJson(
  _AttendanceMarkResponse instance,
) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'type': instance.type,
  'note': instance.note,
  'recordedByName': instance.recordedByName,
  'recordedAt': instance.recordedAt.toIso8601String(),
};
