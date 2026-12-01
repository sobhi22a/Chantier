// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_sub_status_request.freezed.dart';
part 'update_sub_status_request.g.dart';

@Freezed()
abstract class UpdateSubStatusRequest with _$UpdateSubStatusRequest {
  const factory UpdateSubStatusRequest({
    /// Version lue avec le sous-statut.
    required String version,
    required String nameFr,

    /// `gray blue cyan teal green yellow orange red grape violet`.
    required String color,
    String? nameAr,

    /// Ordre d'affichage (0 à 999).
    int? sortOrder,
  }) = _UpdateSubStatusRequest;

  factory UpdateSubStatusRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateSubStatusRequestFromJson(json);
}
