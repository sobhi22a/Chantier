// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_zone_worker_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfZoneWorkerResponse _$ItemsResponseOfZoneWorkerResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfZoneWorkerResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => ZoneWorkerResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfZoneWorkerResponseToJson(
  _ItemsResponseOfZoneWorkerResponse instance,
) => <String, dynamic>{'items': instance.items};
