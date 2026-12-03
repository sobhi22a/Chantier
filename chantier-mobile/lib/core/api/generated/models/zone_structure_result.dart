// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'zone_response.dart';

part 'zone_structure_result.freezed.dart';
part 'zone_structure_result.g.dart';

/// Zones créées par une structure ; `Created = false` et aucune zone si le même `clientId` avait déjà été reçu.
@Freezed()
abstract class ZoneStructureResult with _$ZoneStructureResult {
  const factory ZoneStructureResult({
    required List<ZoneResponse> zones,
    required bool created,
  }) = _ZoneStructureResult;

  factory ZoneStructureResult.fromJson(Map<String, Object?> json) =>
      _$ZoneStructureResultFromJson(json);
}
