// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_month_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttendanceMonthResponse _$AttendanceMonthResponseFromJson(
  Map<String, dynamic> json,
) => _AttendanceMonthResponse(
  month: json['month'] as String,
  today: DateTime.parse(json['today'] as String),
  rows: (json['rows'] as List<dynamic>)
      .map((e) => AttendanceRow.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AttendanceMonthResponseToJson(
  _AttendanceMonthResponse instance,
) => <String, dynamic>{
  'month': instance.month,
  'today': instance.today.toIso8601String(),
  'rows': instance.rows,
};
