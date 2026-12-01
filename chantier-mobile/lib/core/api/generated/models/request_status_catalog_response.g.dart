// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_status_catalog_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestStatusCatalogResponse _$RequestStatusCatalogResponseFromJson(
  Map<String, dynamic> json,
) => _RequestStatusCatalogResponse(
  statuses: (json['statuses'] as List<dynamic>)
      .map(
        (e) => RequestStatusSettingResponse.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  subStatuses: (json['subStatuses'] as List<dynamic>)
      .map((e) => RequestSubStatusResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$RequestStatusCatalogResponseToJson(
  _RequestStatusCatalogResponse instance,
) => <String, dynamic>{
  'statuses': instance.statuses,
  'subStatuses': instance.subStatuses,
};
