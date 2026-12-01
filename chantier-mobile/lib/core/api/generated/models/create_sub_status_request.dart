// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_status.dart';

part 'create_sub_status_request.freezed.dart';
part 'create_sub_status_request.g.dart';

@Freezed()
abstract class CreateSubStatusRequest with _$CreateSubStatusRequest {
  const factory CreateSubStatusRequest({
    /// Statut système auquel le sous-statut se rattache.
    required RequestStatus? parentStatus,
    required String nameFr,

    /// `gray blue cyan teal green yellow orange red grape violet`.
    required String color,
    String? nameAr,

    /// Ordre d'affichage (0 à 999).
    int? sortOrder,
  }) = _CreateSubStatusRequest;

  factory CreateSubStatusRequest.fromJson(Map<String, Object?> json) =>
      _$CreateSubStatusRequestFromJson(json);
}
