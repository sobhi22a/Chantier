// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complete_task_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CompleteTaskBody _$CompleteTaskBodyFromJson(Map<String, dynamic> json) =>
    _CompleteTaskBody(
      completedOn: json['completedOn'] == null
          ? null
          : DateTime.parse(json['completedOn'] as String),
    );

Map<String, dynamic> _$CompleteTaskBodyToJson(_CompleteTaskBody instance) =>
    <String, dynamic>{'completedOn': instance.completedOn?.toIso8601String()};
