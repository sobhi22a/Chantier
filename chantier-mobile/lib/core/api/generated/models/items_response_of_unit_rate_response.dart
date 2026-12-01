// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'unit_rate_response.dart';

part 'items_response_of_unit_rate_response.freezed.dart';
part 'items_response_of_unit_rate_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfUnitRateResponse
    with _$ItemsResponseOfUnitRateResponse {
  const factory ItemsResponseOfUnitRateResponse({
    required List<UnitRateResponse> items,
  }) = _ItemsResponseOfUnitRateResponse;

  factory ItemsResponseOfUnitRateResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfUnitRateResponseFromJson(json);
}
