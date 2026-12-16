// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'unit_response.dart';

part 'items_response_of_unit_response.freezed.dart';
part 'items_response_of_unit_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfUnitResponse with _$ItemsResponseOfUnitResponse {
  const factory ItemsResponseOfUnitResponse({
    required List<UnitResponse> items,
  }) = _ItemsResponseOfUnitResponse;

  factory ItemsResponseOfUnitResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfUnitResponseFromJson(json);
}
