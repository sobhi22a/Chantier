// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'site_type_response.dart';

part 'items_response_of_site_type_response.freezed.dart';
part 'items_response_of_site_type_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfSiteTypeResponse
    with _$ItemsResponseOfSiteTypeResponse {
  const factory ItemsResponseOfSiteTypeResponse({
    required List<SiteTypeResponse> items,
  }) = _ItemsResponseOfSiteTypeResponse;

  factory ItemsResponseOfSiteTypeResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfSiteTypeResponseFromJson(json);
}
