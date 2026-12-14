// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_row.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttendanceRow _$AttendanceRowFromJson(Map<String, dynamic> json) =>
    _AttendanceRow(
      tierId: json['tierId'] as String,
      kind: PayrollPersonKind.fromJson(json['kind'] as String),
      fullName: json['fullName'] as String,
      isActive: json['isActive'] as bool,
      absenceDays: (json['absenceDays'] as num).toDouble(),
      lateCount: (json['lateCount'] as num).toInt(),
      marks: (json['marks'] as List<dynamic>)
          .map(
            (e) => AttendanceMarkResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$AttendanceRowToJson(_AttendanceRow instance) =>
    <String, dynamic>{
      'tierId': instance.tierId,
      'kind': instance.kind,
      'fullName': instance.fullName,
      'isActive': instance.isActive,
      'absenceDays': instance.absenceDays,
      'lateCount': instance.lateCount,
      'marks': instance.marks,
    };
