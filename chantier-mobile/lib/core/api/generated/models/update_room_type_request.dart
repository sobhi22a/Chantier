// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_room_type_request.freezed.dart';
part 'update_room_type_request.g.dart';

/// Renommer un type de local.
@Freezed()
abstract class UpdateRoomTypeRequest with _$UpdateRoomTypeRequest {
  const factory UpdateRoomTypeRequest({
    /// Version lue avec le type ; une version périmée donne 409 `CONFLIT_VERSION`.
    required String version,

    /// Nom en français.
    required String nameFr,

    /// Nom en arabe (facultatif).
    String? nameAr,
  }) = _UpdateRoomTypeRequest;

  factory UpdateRoomTypeRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateRoomTypeRequestFromJson(json);
}
