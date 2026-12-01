// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_status_setting_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestStatusSettingResponse _$RequestStatusSettingResponseFromJson(
  Map<String, dynamic> json,
) => _RequestStatusSettingResponse(
  status: RequestStatus.fromJson(json['status'] as String),
  labelFr: json['labelFr'] as String?,
  labelAr: json['labelAr'] as String?,
  color: json['color'] as String?,
);

Map<String, dynamic> _$RequestStatusSettingResponseToJson(
  _RequestStatusSettingResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'labelFr': instance.labelFr,
  'labelAr': instance.labelAr,
  'color': instance.color,
};
