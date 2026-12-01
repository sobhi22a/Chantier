// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_site_tier_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfSiteTierResponse _$ItemsResponseOfSiteTierResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfSiteTierResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => SiteTierResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfSiteTierResponseToJson(
  _ItemsResponseOfSiteTierResponse instance,
) => <String, dynamic>{'items': instance.items};
