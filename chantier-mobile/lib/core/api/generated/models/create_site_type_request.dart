// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_site_type_request.freezed.dart';
part 'create_site_type_request.g.dart';

/// Nouveau type d'ouvrage.
@Freezed()
abstract class CreateSiteTypeRequest with _$CreateSiteTypeRequest {
  const factory CreateSiteTypeRequest({
    /// Nom en français.
    required String nameFr,

    /// Nom en arabe (facultatif).
    String? nameAr,
  }) = _CreateSiteTypeRequest;

  factory CreateSiteTypeRequest.fromJson(Map<String, Object?> json) =>
      _$CreateSiteTypeRequestFromJson(json);
}
