// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'room_type_response.freezed.dart';
part 'room_type_response.g.dart';

/// Type de local.
@Freezed()
abstract class RoomTypeResponse with _$RoomTypeResponse {
  const factory RoomTypeResponse({
    required String id,

    /// Valeur portée par `roomType` sur les zones ; ne change jamais.
    required String code,
    required String nameFr,
    required String? nameAr,

    /// Type de départ : se renomme et se désactive, ne se supprime pas.
    required bool isSystem,
    required bool isActive,
    required String version,
  }) = _RoomTypeResponse;

  factory RoomTypeResponse.fromJson(Map<String, Object?> json) =>
      _$RoomTypeResponseFromJson(json);
}
