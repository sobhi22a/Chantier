// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'work_task_response.dart';

part 'paged_result_of_work_task_response.freezed.dart';
part 'paged_result_of_work_task_response.g.dart';

/// Liste paginee par numero de page avec total (back-office seulement).
@Freezed()
abstract class PagedResultOfWorkTaskResponse
    with _$PagedResultOfWorkTaskResponse {
  const factory PagedResultOfWorkTaskResponse({
    required List<WorkTaskResponse> items,
    required int page,
    required int pageSize,
    required int totalCount,
  }) = _PagedResultOfWorkTaskResponse;

  factory PagedResultOfWorkTaskResponse.fromJson(Map<String, Object?> json) =>
      _$PagedResultOfWorkTaskResponseFromJson(json);
}
