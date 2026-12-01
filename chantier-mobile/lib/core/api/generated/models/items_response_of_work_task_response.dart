// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'work_task_response.dart';

part 'items_response_of_work_task_response.freezed.dart';
part 'items_response_of_work_task_response.g.dart';

/// Liste sans pagination (petite liste bornee, par exemple les personnes affectees a un chantier).
@Freezed()
abstract class ItemsResponseOfWorkTaskResponse
    with _$ItemsResponseOfWorkTaskResponse {
  const factory ItemsResponseOfWorkTaskResponse({
    required List<WorkTaskResponse> items,
  }) = _ItemsResponseOfWorkTaskResponse;

  factory ItemsResponseOfWorkTaskResponse.fromJson(Map<String, Object?> json) =>
      _$ItemsResponseOfWorkTaskResponseFromJson(json);
}
