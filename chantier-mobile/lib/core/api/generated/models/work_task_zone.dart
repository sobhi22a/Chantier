// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'work_task_zone.freezed.dart';
part 'work_task_zone.g.dart';

/// Zone d'une tâche, de quoi composer son libellé.
@Freezed()
abstract class WorkTaskZone with _$WorkTaskZone {
  const factory WorkTaskZone({
    required String zoneId,
    required String block,
    required double? elevation,
    required String? roomType,
    required int? roomNumber,
    required String? roomLabel,

    /// Superficie de la zone en m².
    required double? area,
  }) = _WorkTaskZone;

  factory WorkTaskZone.fromJson(Map<String, Object?> json) =>
      _$WorkTaskZoneFromJson(json);
}
