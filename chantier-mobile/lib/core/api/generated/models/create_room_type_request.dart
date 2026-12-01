// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_room_type_request.freezed.dart';
part 'create_room_type_request.g.dart';

/// Nouveau type de local.
@Freezed()
abstract class CreateRoomTypeRequest with _$CreateRoomTypeRequest {
  const factory CreateRoomTypeRequest({
    /// Nom en français.
    required String nameFr,

    /// Nom en arabe (facultatif).
    String? nameAr,
  }) = _CreateRoomTypeRequest;

  factory CreateRoomTypeRequest.fromJson(Map<String, Object?> json) =>
      _$CreateRoomTypeRequestFromJson(json);
}
