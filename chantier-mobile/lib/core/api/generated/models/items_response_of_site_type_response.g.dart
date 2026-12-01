// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_site_type_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfSiteTypeResponse _$ItemsResponseOfSiteTypeResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfSiteTypeResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => SiteTypeResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfSiteTypeResponseToJson(
  _ItemsResponseOfSiteTypeResponse instance,
) => <String, dynamic>{'items': instance.items};
