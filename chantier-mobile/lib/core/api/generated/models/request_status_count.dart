// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'request_status.dart';

part 'request_status_count.freezed.dart';
part 'request_status_count.g.dart';

/// Nombre de lignes d'une demande dans un statut.
@Freezed()
abstract class RequestStatusCount with _$RequestStatusCount {
  const factory RequestStatusCount({
    required RequestStatus status,
    required int count,
  }) = _RequestStatusCount;

  factory RequestStatusCount.fromJson(Map<String, Object?> json) =>
      _$RequestStatusCountFromJson(json);
}
