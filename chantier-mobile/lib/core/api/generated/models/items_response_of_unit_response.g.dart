// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_unit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfUnitResponse _$ItemsResponseOfUnitResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfUnitResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => UnitResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfUnitResponseToJson(
  _ItemsResponseOfUnitResponse instance,
) => <String, dynamic>{'items': instance.items};
