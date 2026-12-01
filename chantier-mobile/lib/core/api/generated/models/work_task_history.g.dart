// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_task_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkTaskHistory _$WorkTaskHistoryFromJson(Map<String, dynamic> json) =>
    _WorkTaskHistory(
      fromStatus: json['fromStatus'] == null
          ? null
          : WorkTaskStatus.fromJson(json['fromStatus'] as String),
      toStatus: WorkTaskStatus.fromJson(json['toStatus'] as String),
      progress: (json['progress'] as num?)?.toInt(),
      reason: json['reason'] as String?,
      byName: json['byName'] as String?,
      at: DateTime.parse(json['at'] as String),
    );

Map<String, dynamic> _$WorkTaskHistoryToJson(_WorkTaskHistory instance) =>
    <String, dynamic>{
      'fromStatus': instance.fromStatus,
      'toStatus': instance.toStatus,
      'progress': instance.progress,
      'reason': instance.reason,
      'byName': instance.byName,
      'at': instance.at.toIso8601String(),
    };
