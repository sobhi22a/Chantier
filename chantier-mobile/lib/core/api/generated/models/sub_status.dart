// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'sub_status.freezed.dart';
part 'sub_status.g.dart';

@Freezed()
abstract class SubStatus with _$SubStatus {
  const factory SubStatus({
    required String id,
    required String nameFr,
    required String? nameAr,
    required String color,
  }) = _SubStatus;

  factory SubStatus.fromJson(Map<String, Object?> json) =>
      _$SubStatusFromJson(json);
}
