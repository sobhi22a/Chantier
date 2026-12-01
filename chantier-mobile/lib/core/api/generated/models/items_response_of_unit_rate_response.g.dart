// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_unit_rate_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfUnitRateResponse _$ItemsResponseOfUnitRateResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfUnitRateResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => UnitRateResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfUnitRateResponseToJson(
  _ItemsResponseOfUnitRateResponse instance,
) => <String, dynamic>{'items': instance.items};
