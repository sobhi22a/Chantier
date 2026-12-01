// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_response_of_room_type_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ItemsResponseOfRoomTypeResponse _$ItemsResponseOfRoomTypeResponseFromJson(
  Map<String, dynamic> json,
) => _ItemsResponseOfRoomTypeResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => RoomTypeResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ItemsResponseOfRoomTypeResponseToJson(
  _ItemsResponseOfRoomTypeResponse instance,
) => <String, dynamic>{'items': instance.items};
