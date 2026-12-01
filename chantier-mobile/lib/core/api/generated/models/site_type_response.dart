// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'site_type_response.freezed.dart';
part 'site_type_response.g.dart';

/// Type d'ouvrage.
@Freezed()
abstract class SiteTypeResponse with _$SiteTypeResponse {
  const factory SiteTypeResponse({
    required String id,

    /// Valeur portée par `type` sur les chantiers ; ne change jamais.
    required String code,
    required String nameFr,
    required String? nameAr,

    /// Type de départ : se renomme et se désactive, ne se supprime pas.
    required bool isSystem,
    required bool isActive,
    required String version,
  }) = _SiteTypeResponse;

  factory SiteTypeResponse.fromJson(Map<String, Object?> json) =>
      _$SiteTypeResponseFromJson(json);
}
