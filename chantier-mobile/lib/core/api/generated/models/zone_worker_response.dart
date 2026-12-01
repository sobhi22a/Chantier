// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'quantity.dart';
import 'work_task_status.dart';

part 'zone_worker_response.freezed.dart';
part 'zone_worker_response.g.dart';

/// Qui travaille sur une zone : une ligne par tâche non annulée.
@Freezed()
abstract class ZoneWorkerResponse with _$ZoneWorkerResponse {
  const factory ZoneWorkerResponse({
    required String zoneId,
    required String taskId,
    required String taskNumber,
    required String tierId,
    required String workerName,
    required String tradeId,
    required String tradeNameFr,
    required String? tradeNameAr,
    required Quantity quantity,
    required WorkTaskStatus status,
    required int progress,
  }) = _ZoneWorkerResponse;

  factory ZoneWorkerResponse.fromJson(Map<String, Object?> json) =>
      _$ZoneWorkerResponseFromJson(json);
}
