// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'room_type_response.dart';

part 'items_response_of_room_type_response.freezed.dart';
part 'items_response_of_room_type_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfRoomTypeResponse
    with _$ItemsResponseOfRoomTypeResponse {
  const factory ItemsResponseOfRoomTypeResponse({
    required List<RoomTypeResponse> items,
  }) = _ItemsResponseOfRoomTypeResponse;

  factory ItemsResponseOfRoomTypeResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfRoomTypeResponseFromJson(json);
}
