// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_status_count.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestStatusCount _$RequestStatusCountFromJson(Map<String, dynamic> json) =>
    _RequestStatusCount(
      status: RequestStatus.fromJson(json['status'] as String),
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$RequestStatusCountToJson(_RequestStatusCount instance) =>
    <String, dynamic>{'status': instance.status, 'count': instance.count};
