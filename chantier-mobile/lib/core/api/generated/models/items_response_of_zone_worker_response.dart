// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'zone_worker_response.dart';

part 'items_response_of_zone_worker_response.freezed.dart';
part 'items_response_of_zone_worker_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfZoneWorkerResponse
    with _$ItemsResponseOfZoneWorkerResponse {
  const factory ItemsResponseOfZoneWorkerResponse({
    required List<ZoneWorkerResponse> items,
  }) = _ItemsResponseOfZoneWorkerResponse;

  factory ItemsResponseOfZoneWorkerResponse.fromJson(
    Map<String, Object?> json,
  ) => _$ItemsResponseOfZoneWorkerResponseFromJson(json);
}
