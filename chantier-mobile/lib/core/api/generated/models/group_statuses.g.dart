// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_statuses.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GroupStatuses _$GroupStatusesFromJson(Map<String, dynamic> json) =>
    _GroupStatuses(
      status: Status2.fromJson(json['status'] as String),
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$GroupStatusesToJson(_GroupStatuses instance) =>
    <String, dynamic>{'status': instance.status, 'count': instance.count};
